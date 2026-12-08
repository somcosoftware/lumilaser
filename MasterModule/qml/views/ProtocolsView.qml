import QtQuick
import QtQuick.Layouts
import arranging as Arranging
import interactive as Interactive
import visual as Visual
import AppControllers

Arranging.BaseBackground {
  id: root
  objectName: "protocolsView"

  title.text: "Pre-defined protocols"
  showBackButton: false

  contentItem: GridLayout {
    id: layout

    rowSpacing: WindowManager.baseMarginsSize
    columnSpacing: WindowManager.baseMarginsSize
    columns: 2

    Repeater {
      model: ParametersManager.predefinedProtocols

      ProtocolButton {
        required property var modelData
        required property int index

        objectName: "protocolButton" + index
        Layout.fillWidth: (implicitWidth < layout.implicitWidth)
        Layout.fillHeight: true

        source: modelData.imageSource
        text: modelData.name

        onClicked: {
          ParametersManager.setOperationIndex(index);
          StateController.setCurrentState(StateController.BodyPartSelection);
        }
      }
    }
  }

  // Background rectangle with gradient + border
  component ProtocolButton: Rectangle {
    id: card

    property alias text: protocolName.text
    property alias source: protocolImage.source

    signal clicked

    radius: 15
    border.color: "#1D4744"  // rgba(29, 71, 68, 1)
    border.width: 1

    // Linear gradient background
    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: "#AA0C2D34"
      }  // rgba(12, 45, 52, 1)
      GradientStop {
        position: 1.0
        color: "#AA081E1E"
      }  // rgba(8, 30, 31, 1)
    }

    Image {
      id: protocolImage

      anchors {
        left: parent.left
        verticalCenter: parent.verticalCenter

        leftMargin: 50
      }

      width: 93
      height: 93

      mipmap: true
    }

    Visual.Text {
      id: protocolName

      anchors {
        left: protocolImage.right
        verticalCenter: parent.verticalCenter

        leftMargin: 20
      }

      width: 220

      wrapMode: Text.WordWrap
      color: "white"
    }

    MouseArea {
      objectName: card.objectName + "MouseArea"
      anchors.fill: parent

      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor

      onClicked: card.clicked()
    }
  }
}
