import QtQuick
import interactive as Interactive
import arranging as Arranging
import AppControllers

Arranging.BaseBackground {
  id: root

  title.text: "Service View"
  onBackButtonClicked: StateController.setCurrentState(StateController.Home)

  contentItem: Item {
    Column {
      spacing: 10

      ServiceButton {
        readonly property string currentScreenMode: WindowManager.fullScreenMode ? "FullScreen" : "Windowed"

        description.text: "Toggle Screen Mode: " + currentScreenMode

        onClicked: WindowManager.setFullScreenMode(!WindowManager.fullScreenMode)
      }

      ServiceButton {
        description.text: "Quit App"

        onClicked: Qt.quit()
      }

      ServiceButton {
        description.text: "Show system info: " + WindowManager.showSystemInfo

        onClicked: WindowManager.setShowSystemInfo(!WindowManager.showSystemInfo)
      }

      ServiceButton {
        description.text: "Model rotation: " + HumanViewController.modelRotationEnabled

        onClicked: HumanViewController.setModelRotationEnabled(!HumanViewController.modelRotationEnabled)
      }
    }
  }

  component ServiceButton: Interactive.SideMenuButton {
    width: 420
    height: 120
  }
}
