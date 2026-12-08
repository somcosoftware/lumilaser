import QtQuick
import QtQuick.Layouts
import arranging as Arranging
import visual as Visual
import interactive as Interactive
import AppControllers

Arranging.BaseBackground {
  id: root
  objectName: "muscleSelectionView"

  readonly property int buttonsHeight: 70
  property string selected: ""

  title.text: ParametersManager.currentOperationName

  onBackButtonClicked: StateController.setCurrentState(StateController.BodyPartSelection)
  contentItem: Item {
    Visual.Text {
      id: actionText
      objectName: "musclePrompt"

      anchors {
        top: parent.top
        left: parent.left

        leftMargin: 5
      }

      text: "Select " + Arranging.BodyParts.group(ParametersManager.operationBodyPart) + " muscle"

      color: "gray"
      font.pixelSize: 32
    }

    // Filled column by column, five muscles each.
    Grid {
      id: buttons

      anchors {
        top: parent.top
        left: parent.left
        topMargin: 80
        leftMargin: 10
      }

      rows: 5
      flow: Grid.TopToBottom
      columnSpacing: 15
      rowSpacing: 10

      Repeater {
        model: Arranging.BodyParts.musclesOf(ParametersManager.operationBodyPart)

        delegate: MuscleButton {}
      }
    }

    Interactive.WideIconButton {
      objectName: "adjustParametersButton"
      anchors {
        left: buttons.left
        bottom: parent.bottom

        bottomMargin: 15
      }

      width: 430
      height: 84

      enabled: root.selected != ""
      source: "qrc:/icons/AdjustmentsIcon.svg"
      text: "Adjust parameters"

      onClicked: {
        ParametersManager.setOperationMuscle(root.selected);
        StateController.setCurrentState(StateController.PreDefinedProcedureAdjustParameters);
      }
    }
  }

  component MuscleButton: Interactive.SideMenuButton {
    required property int index
    required property var modelData
    readonly property string muscleName: modelData.name

    objectName: "muscleButton" + index
    width: 300
    height: root.buttonsHeight
    description.text: muscleName + " (" + modelData.mark + ")"
    isSelected: root.selected === muscleName

    onClicked: root.selected = isSelected ? "" : muscleName
  }
}
