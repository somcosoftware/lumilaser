import QtQuick
import arranging as Arranging
import visual as Visual
import AppControllers

Arranging.BaseBackground {
  id: root
  objectName: "bodyPartSelectorView"

  title.text: ParametersManager.currentOperationName

  onBackButtonClicked: StateController.setCurrentState(StateController.Home)

  contentItem: Item {
    Visual.Text {
      anchors {
        top: parent.top
        left: parent.left

        leftMargin: 5
      }

      text: "Select Body part"
      color: "gray"
      font.pixelSize: 32
    }
  }
}
