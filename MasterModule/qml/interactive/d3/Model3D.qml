import QtQuick
import QtQuick3D
import QtQuick3D.AssetUtils
import AppControllers

Item {
  id: root

  readonly property int appState: StateController.currentState
  readonly property bool disableModelMove: appState === StateController.MuscleSelection || appState === StateController.BodyPartSelection
  // The start screens, where the model turns on its own.
  readonly property bool onStartScreen: appState === StateController.Home || appState === StateController.ProcedureSelect

  implicitWidth: 100
  implicitHeight: 100

  Component.onCompleted: {
    parameters.resetView();
  }

  View3D {
    id: view3D

    anchors.fill: parent

    DirectionalLight {
      eulerRotation: "-30, -20, -40"
      ambientColor: "#333"
      castsShadow: false
    }

    PerspectiveCamera {
      id: camera
    }

    RuntimeLoader {
      id: loader

      readonly property var defaultVector: Qt.vector3d(wheelHandler.factor, wheelHandler.factor, wheelHandler.factor)

      // Camera framing per body part while choosing a muscle.
      readonly property var zoomPoses: ({
          head: {
            scale: 250,
            x: 60,
            y: -135,
            yaw: -20
          },
          chest: {
            scale: 220,
            x: 60,
            y: -25,
            yaw: -10
          },
          rightArm: {
            scale: 220,
            x: 130,
            y: -25,
            yaw: -10
          },
          leftArm: {
            scale: 220,
            x: -30,
            y: -25,
            yaw: -10
          },
          rightHip: {
            scale: 220,
            x: 90,
            y: 80,
            yaw: -10
          },
          leftHip: {
            scale: 220,
            x: 25,
            y: 80,
            yaw: -10
          },
          rightCalf: {
            scale: 220,
            x: 90,
            y: 185,
            yaw: -10
          },
          leftCalf: {
            scale: 220,
            x: 25,
            y: 185,
            yaw: -10
          }
        })
      // Never undefined, so the bindings below stay valid while the state is being left.
      readonly property var zoomPose: zoomPoses[ParametersManager.operationBodyPart] ?? zoomPoses.chest

      states: State {
        name: "zoomed"
        when: StateController.currentState === StateController.MuscleSelection && ParametersManager.operationBodyPart in loader.zoomPoses

        PropertyChanges {
          target: loader
          scale: Qt.vector3d(loader.zoomPose.scale, loader.zoomPose.scale, loader.zoomPose.scale)
          position: Qt.vector3d(loader.zoomPose.x, loader.zoomPose.y, 0)
          eulerRotation: Qt.vector3d(0, loader.zoomPose.yaw, 0)
        }
      }

      source: WindowManager.modelSource
      scale: defaultVector

      pivot: Qt.vector3d((bounds.maximum.x + bounds.minimum.x), (bounds.maximum.y + bounds.minimum.y) / 2 + 0.85, (bounds.maximum.z + bounds.minimum.z))

      onBoundsChanged: {
        parameters.updateBounds(bounds);
      }

      onErrorStringChanged: {
        if (source.toString() !== "") {
          console.log("Model 3D loader error string: ", errorString);
        }
      }
      onEulerRotationChanged: {
        if (!HumanViewController.modelRotationEnabled) {
          return;
        }

        if (StateController.currentState !== StateController.Home && StateController.currentState !== StateController.PreDefinedProtocols) {
          return;
        }

        if (loader.eulerRotation.y.toFixed(0) % 360 === 0 && !rotateHandler.active) {
          parameters.resetView();
          animation.waitForTimerTrigger = true;
          restartAnimationTimer.start();
        }
      }

      // When !HumanViewController.modelRotationEnabled restartAnimationTimer is not started.
      Timer {
        id: restartAnimationTimer

        interval: 10000

        onTriggered: {
          loader.eulerRotation.y += 1; // To omit loader.eulerRotation.y.toFixed(0) % 360 === 0 check.
          animation.waitForTimerTrigger = false;
        }
      }

      PropertyAnimation on eulerRotation {
        id: animation

        property bool waitForTimerTrigger: false

        running: root.onStartScreen && !rotateHandler.active && !animation.waitForTimerTrigger && HumanViewController.modelRotationEnabled

        loops: Animation.Infinite
        from: Qt.vector3d(0, loader.eulerRotation.y, 0)
        to: Qt.vector3d(0, loader.eulerRotation.y + 360, 0)
        duration: 20000 // 20 seconds full rotation
      }
    }
  }

  Connections {
    target: StateController

    function onCurrentStateChanged() {
      switch (StateController.currentState) {
      case StateController.PreDefinedProtocols:
      case StateController.History:
      case StateController.CustomProcedureAdjustParameters:
        parameters.resetView();
        break;
      }
    }
  }

  WheelHandler {
    id: wheelHandler

    property real factor: 10.0

    enabled: !root.disableModelMove

    onWheel: event => updateFactor(event)

    function updateFactor(event) {
      if (event.angleDelta.y > 0) {
        factor *= 1.1;
        factor = Math.min(factor, 472);
      } else {
        factor /= 1.1;
        factor = Math.max(factor, 77);

        if (factor === 77) {
          parameters.yResetPosition();
        }
      }
    }
  }

  // Drag to rotate (and, when zoomed in, to move the model up and down). Driven by the drag
  // distance, not the pointer velocity, so the speed does not depend on the mouse event rate.
  // A PointHandler only watches the point: a DragHandler here would keep presses from reaching the
  // Somco logo (Service mode long-press), which lies under this view.
  PointHandler {
    id: rotateHandler

    // Degrees of rotation and pivot units per dragged pixel (720 px = one full turn).
    readonly property real degreesPerPixel: 0.5
    readonly property real pivotPerPixel: 0.003

    property real startRotationY: 0
    property real startPivotY: 0

    target: null
    enabled: !root.disableModelMove

    onActiveChanged: {
      if (active) {
        startRotationY = loader.eulerRotation.y;
        startPivotY = loader.pivot.y;
      }
    }

    onPointChanged: {
      if (!active) {
        return;
      }

      const dx = point.position.x - point.pressPosition.x;
      const dy = point.position.y - point.pressPosition.y;

      loader.eulerRotation.y = (startRotationY + dx * degreesPerPixel) % 360;

      // Vertical model movement allow only when model is zoomed.
      if (wheelHandler.factor > 120) {
        loader.pivot.y = Math.max(0.3, Math.min(2.2, startPivotY + dy * pivotPerPixel));
      }
    }
  }

  QtObject {
    id: parameters

    property real boundsDiameter
    property vector3d boundsCenter
    property vector3d boundsSize

    function yResetPosition() {
      loader.pivot.y = 1.85;
    }

    function resetView() {
      camera.position = Qt.vector3d(0, -143, 155);
      camera.eulerRotation = Qt.vector3d(0, 0, 0);
      loader.eulerRotation = Qt.vector3d(0, 0, 0);
      yResetPosition();
      parameters.resetScale();
      parameters.resetPosition();
    }

    function resetScale() {
      wheelHandler.factor = (boundsDiameter) ? (150 / boundsDiameter) : 1.0;
    }

    function resetPosition() {
      loader.position = Qt.vector3d(-boundsCenter.x * wheelHandler.factor, -boundsCenter.y * wheelHandler.factor, -boundsCenter.z * wheelHandler.factor);
    }

    function updateBounds(bounds) {
      boundsSize = Qt.vector3d(bounds.maximum.x - bounds.minimum.x, bounds.maximum.y - bounds.minimum.y, bounds.maximum.z - bounds.minimum.z);
      boundsCenter = Qt.vector3d((bounds.maximum.x + bounds.minimum.x) / 2, (bounds.maximum.y + bounds.minimum.y) / 2, (bounds.maximum.z + bounds.minimum.z) / 2);
      boundsDiameter = Math.max(boundsSize.x, boundsSize.y, boundsSize.z);
      parameters.resetView();
    }
  }
}
