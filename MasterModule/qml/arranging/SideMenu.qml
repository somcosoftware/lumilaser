import QtQuick
import QtQuick.Layouts
import visual as Visual
import interactive as Interactive
import AppControllers

Item {
  id: root

  readonly property bool selectProcedureMode: {
    switch (StateController.currentState) {
    case StateController.ProcedureSelect:
    case StateController.PreDefinedProtocols:
    case StateController.CustomProcedureAdjustParameters:
      return true;
    default:
      return false;
    }
  }

  readonly property var startupModel: [
    {
      name: "proceduresButton",
      description: "Procedures",
      imageSource: "qrc:/icons/Molecule.svg",
      selectedImage: "",
      target: StateController.ProcedureSelect
    },
    {
      name: "historyButton",
      description: "Procedures Records",
      imageSource: "qrc:/icons/Settings.svg",
      selectedImage: "",
      target: StateController.History
    }
  ]

  readonly property var proceduresModel: [
    {
      name: "predefinedProtocolsButton",
      description: "Pre-defined protocols",
      imageSource: "qrc:/icons/ManBackCalves.svg",
      selectedImage: "qrc:/icons/GlowingManBack.svg",
      target: StateController.PreDefinedProtocols
    },
    {
      name: "customProcedureButton",
      description: "Custom procedure",
      imageSource: "qrc:/icons/CustomProcedure.svg",
      selectedImage: "qrc:/icons/GlowingCustomProcedure.svg",
      target: StateController.CustomProcedureAdjustParameters
    }
  ]

  ColumnLayout {
    id: layout

    anchors {
      fill: parent
      margins: 30
    }
    spacing: 20

    Image {
      source: "qrc:/icons/LumilaserLogo.svg"
    }

    Item {
      id: innerContainer

      Layout.fillHeight: true
      Layout.fillWidth: true

      ColumnLayout {
        anchors {
          fill: parent

          topMargin: root.selectProcedureMode ? 0 : 30
          bottomMargin: root.selectProcedureMode ? 0 : 20
        }

        spacing: 30

        Item {
          id: backItem

          Layout.fillWidth: true
          Layout.preferredHeight: 50

          visible: root.selectProcedureMode

          RowLayout {
            anchors.fill: parent

            Image {
              Layout.fillHeight: true
              Layout.preferredWidth: implicitHeight

              Layout.alignment: Qt.AlignLeft

              source: "qrc:/icons/ArrowLeft.svg"

              MouseArea {
                objectName: "sideMenuBackButton"
                anchors.fill: parent

                hoverEnabled: true

                cursorShape: Qt.PointingHandCursor

                onClicked: StateController.setCurrentState(StateController.Home)
              }
            }

            Text {
              Layout.alignment: Qt.AlignRight

              text: "Procedures"
              font.pixelSize: 23
              color: "white"
            }
          }
        }

        Repeater {
          model: StateController.currentState === StateController.Home ? root.startupModel : root.proceduresModel

          Interactive.SideMenuButton {
            required property var modelData

            objectName: modelData.name
            Layout.fillWidth: (implicitWidth < layout.implicitWidth)
            Layout.fillHeight: true
            description {
              text: modelData.description
              font.pixelSize: root.selectProcedureMode ? 20 : 30
            }
            pictogram.source: isSelected ? modelData.selectedImage : modelData.imageSource
            isSelected: StateController.currentState === modelData.target

            idleBackgroundItem: Rectangle {
              radius: 12
              color: "transparent"
              border.color: Qt.rgba(1, 1, 1, 0.25) // match the glowing lines
              border.width: 1
            }

            onClicked: {
              // Choosing a kind of procedure also records which kind it is.
              if (StateController.currentState !== StateController.Home) {
                StateController.setUsePredefined(modelData.target === StateController.PreDefinedProtocols);
              }
              StateController.setCurrentState(modelData.target);
            }
          }
        }
      }
    }
  }
}
