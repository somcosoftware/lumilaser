import QtQuick
import QtQuick.Layouts
import "." as App
import arranging as Arranging
import views as Views
import interactive as Interactive
import visual as Visual
import AppControllers

Window {
  id: root

  visible: true
  color: "#081114"
  title: "LumiLaser"
  width: 1280
  height: 720

  // Windowed (-w): a fixed 1280x720 window. Fullscreen: the window takes the whole screen and
  // the fixed 1280x720 scene below is centred in it, with the window colour around it.
  minimumWidth: 1280
  maximumWidth: 1280
  minimumHeight: 720
  maximumHeight: 720

  // Applied in this order because some window managers (e.g. mutter) refuse fullscreen for a
  // window whose maximum size is smaller than the screen. Service view can switch at run time.
  function applyScreenMode() {
    if (WindowManager.fullScreenMode) {
      maximumWidth = Math.max(1280, Screen.width);
      maximumHeight = Math.max(720, Screen.height);
      visibility = Window.FullScreen;
    } else {
      visibility = Window.Windowed;
      maximumWidth = 1280;
      maximumHeight = 720;
    }
  }

  Component.onCompleted: applyScreenMode()

  // Going back to a start screen forgets the previous selection.
  Connections {
    target: StateController

    function onCurrentStateChanged() {
      if ([StateController.Home, StateController.ProcedureSelect, StateController.PreDefinedProtocols].includes(StateController.currentState)) {
        ParametersManager.setOperationIndex(-1);
        ParametersManager.setOperationMuscle("");
      }
    }
  }

  Connections {
    target: WindowManager

    function onFullScreenModeChanged() {
      root.applyScreenMode();
    }
  }

  // The whole UI is laid out for 1280x720 (no scaling). Everything is positioned in scene
  // coordinates, e.g. BodyPartAreas uses a fixed centre x = 640.
  Item {
    id: scene

    anchors.centerIn: parent
    width: 1280
    height: 720
    clip: true

    Image {
      anchors.fill: parent

      source: "qrc:/background/Background.png"

      Image {
        id: ssLogo

        anchors {
          right: parent.right
          bottom: parent.bottom

          rightMargin: 40
          bottomMargin: 40
        }

        height: 40
        width: 160

        source: "qrc:/icons/SomcosoftwareFullLogo.svg"

        // Hold the logo for 2 s to open the Service view.
        MouseArea {
          anchors.fill: parent

          pressAndHoldInterval: 2000

          LoggingCategory {
            id: emissionLog
            name: "lasermedical.emission"
          }

          onPressAndHold: {
            // No Service view while the LED/laser is on (procedure running).
            if (ParametersManager.emissionActive) {
              console.info(emissionLog, "Service long-press blocked: procedure running");
              return;
            }
            StateController.setCurrentState(StateController.Service);
          }
        }
      }
    }

    RowLayout {
      id: mainPageLayout

      anchors.fill: parent

      spacing: 0

      Item {
        id: sideMenuContainer

        Layout.fillHeight: true
        Layout.preferredWidth: sideMenu.selectProcedureMode ? 430 : 600
        visible: StateController.currentState === StateController.Home || sideMenu.selectProcedureMode

        Rectangle {
          id: rightLine

          anchors {
            top: parent.top
            right: parent.right
            bottom: parent.bottom
          }

          width: 1

          color: "#0C5362" // Figma.
        }

        Arranging.SideMenu {
          id: sideMenu

          anchors.fill: parent
        }
      }

      Item {
        id: pageContentContainer

        Layout.fillHeight: true
        Layout.fillWidth: true

        Views.D3View {
          id: human3dViewBackground

          anchors.fill: parent

          useHeavyOpacity: StateController.currentState !== StateController.PreDefinedProtocols
          humanBlurred: {
            switch (StateController.currentState) {
            case StateController.History:
            case StateController.PreDefinedProtocols:
            case StateController.PreDefinedProcedureAdjustParameters:
            case StateController.CustomProcedureAdjustParameters:
            case StateController.Procedure:
            case StateController.Service:
              return true;
            default:
              return false;
            }
          }
        }

        Loader {
          id: viewLoader

          anchors.fill: parent

          // Home and ProcedureSelect show only the side menu and the 3D model.
          sourceComponent: {
            switch (StateController.currentState) {
            case StateController.PreDefinedProtocols:
              return protocolsViewComponent;
            case StateController.BodyPartSelection:
              return selectBodyPartsView;
            case StateController.MuscleSelection:
              return muscleSelectionView;
            case StateController.CustomProcedureAdjustParameters:
            case StateController.PreDefinedProcedureAdjustParameters:
              return parametersViewComponent;
            case StateController.Procedure:
              return timerPageComponent;
            case StateController.History:
              return historyViewComponent;
            case StateController.Service:
              return serviceView;
            default:
              return null;
            }
          }

          Component {
            id: protocolsViewComponent

            Views.ProtocolsView {}
          }

          Component {
            id: selectBodyPartsView

            Views.BodyPartSelectorView {}
          }

          Component {
            id: muscleSelectionView

            Views.MuscleSelectionView {}
          }

          Component {
            id: parametersViewComponent

            Views.ParametersView {}
          }

          Component {
            id: historyViewComponent

            Views.HistoryView {}
          }

          Component {
            id: timerPageComponent

            App.TimerPage {}
          }

          Component {
            id: serviceView

            Views.ServiceView {}
          }
        }
      }
    }

    // Put it here, because 3D model is going though a top bar.
    Interactive.BodyPartAreas {
      anchors {
        fill: parent

        topMargin: 30
        bottomMargin: 80
        leftMargin: 410
        rightMargin: 400
      }

      leftOffset: anchors.leftMargin
      topOffset: 45

      visible: StateController.currentState === StateController.BodyPartSelection
    }

    Visual.PerformanceStatsOverlay {
      anchors {
        left: parent.left
        bottom: parent.bottom

        leftMargin: 60
      }

      visible: WindowManager.showSystemInfo
    }
  }
}
