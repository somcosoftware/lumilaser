import QtQuick
import QtQuick.Layouts
import visual as Visual
import AppControllers

Item {
  id: root

  property alias title: title

  property Component contentItem
  property bool showBackButton: true

  signal backButtonClicked

  component TopBarImageButton: Image {
    id: topBarImageButton
    Layout.preferredHeight: 40
    Layout.preferredWidth: 40

    signal clicked

    MouseArea {
      objectName: topBarImageButton.objectName + "MouseArea"
      anchors.fill: parent

      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor

      onClicked: topBarImageButton.clicked()
    }
  }

  ColumnLayout {
    id: pageLayout

    anchors {
      fill: parent
      margins: 20
    }

    spacing: 20

    Item {
      id: topBar

      Layout.fillWidth: true
      Layout.preferredHeight: 60

      height: 80

      Row {
        anchors {
          left: parent.left
          verticalCenter: parent.verticalCenter
        }

        spacing: 30

        TopBarImageButton {
          id: backButton
          objectName: "backButton"

          source: "qrc:/icons/ArrowLeft.svg"
          visible: root.showBackButton

          onClicked: root.backButtonClicked()
        }

        Visual.Text {
          id: title

          color: "white"
          font.pixelSize: 32
          text: "Pre-defined protocols"
        }
      }

      Row {
        id: topBarButtonsRow

        anchors {
          right: parent.right
          verticalCenter: parent.verticalCenter
        }

        spacing: 20

        // Not interactive yet (no help content): a plain image, no pointing-hand cursor.
        Image {
          Layout.alignment: Qt.AlignRight

          source: "qrc:/icons/Help.svg"
        }
      }

      Visual.Text {
        anchors {
          right: parent.right
          verticalCenter: parent.verticalCenter

          rightMargin: 80
        }

        face: "Poppins300"
        font.pixelSize: 24
        text: {
          const bodyPart = BodyParts.label(ParametersManager.operationBodyPart);
          return [ParametersManager.currentOperationName, bodyPart, ParametersManager.operationMuscle].join(" - ");
        }
        visible: StateController.usePredefined && StateController.currentState === StateController.PreDefinedProcedureAdjustParameters
      }
    }

    Loader {
      id: contentLoader

      Layout.fillHeight: true
      Layout.fillWidth: true

      sourceComponent: root.contentItem
    }
  }
}
