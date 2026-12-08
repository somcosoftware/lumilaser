import QtQuick
import QtQuick.Layouts
import arranging as Arranging
import visual as Visual
import AppControllers

Arranging.BaseBackground {
  id: root
  objectName: "historyView"

  title.text: "Procedures history"

  onBackButtonClicked: StateController.setCurrentState(StateController.Home)

  contentItem: Item {
    Flickable {
      anchors.fill: parent

      contentHeight: layout.implicitHeight + WindowManager.baseItemSize + WindowManager.baseMarginsSize
      clip: true

      ColumnLayout {
        id: layout
        objectName: "historyList"

        anchors {
          top: parent.top
          left: parent.left
          right: parent.right
          bottom: parent.bottom
          margins: WindowManager.baseMarginsSize
        }

        Repeater {
          id: repeater

          model: HistoryManager.history

          Visual.ParametersTile {
            objectName: "historyRecord"

            Layout.fillWidth: true
            Layout.preferredHeight: 300

            isHistory: true

            operationName: modelData.operationName
            operationDate: modelData.operationDate
            time: modelData.time
            power: modelData.power
            dutyCycle: modelData.dutyCycle
            fluence: modelData.fluence
            stopped: modelData.stopped
          }
        }
      }
    }

    Visual.Text {
      anchors.centerIn: parent
      font.pixelSize: WindowManager.fontSizeVeryBig
      visible: (repeater.model.length === 0)
      text: "No medical records"
    }
  }
}
