import QtQuick
import QtQuick.Controls
import visual as Visual
import interactive.d3 as Interactive3D
import QtQuick.Effects
import AppControllers

Item {
  id: root

  property bool humanBlurred: true
  property bool useHeavyOpacity: true

  Rectangle {
    id: bg

    anchors.fill: parent
    color: "transparent"
  }

  Interactive3D.Model3D {
    id: model3D

    anchors.fill: parent

    visible: !root.humanBlurred
  }

  Visual.Icon {
    anchors {
      top: parent.top
      right: parent.right
      margins: WindowManager.baseMarginsSize
    }
    source: "qrc:/icons/3d.svg"
    fillMode: Image.PreserveAspectFit

    visible: StateController.currentState === StateController.Home || StateController.currentState === StateController.ProcedureSelect

    // Emergency close: 6 taps, each within 3 s of the previous one. Quits through the normal path
    // (Qt.quit), so the LED/laser switch-off on aboutToQuit still runs.
    MouseArea {
      id: emergencyCloseButton

      property int emergencyCloseCount: 0

      anchors.fill: parent

      onClicked: {
        ++emergencyCloseCount;
        emergencyCloseResetTimer.restart();
        if (emergencyCloseCount >= 6) {
          Qt.callLater(Qt.quit);
        }
      }

      Timer {
        id: emergencyCloseResetTimer

        interval: 3000
        onTriggered: emergencyCloseButton.emergencyCloseCount = 0
      }
    }
  }

  // Blur effect layer. layer.enabled keeps the blurred result in one texture, so frames where
  // only the page on top changes draw that texture instead of running the blur again.
  MultiEffect {
    id: blurEffect

    anchors.fill: model3D
    layer.enabled: visible

    source: model3D
    blurEnabled: true
    blur: 1.0
    blurMax: 64
    visible: root.humanBlurred
  }

  Rectangle {
    id: darkerTopLayer

    anchors.fill: parent

    visible: root.humanBlurred
    color: "black"
    opacity: root.useHeavyOpacity ? 0.8 : 0.5
  }
}
