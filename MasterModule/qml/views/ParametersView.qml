import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import AppControllers
import arranging as Arranging
import interactive as Interactive
import visual as Visual

Arranging.BaseBackground {
  id: root
  objectName: "parametersView"

  showBackButton: StateController.currentState !== StateController.CustomProcedureAdjustParameters
  title.text: "Adjust parameters"

  onBackButtonClicked: StateController.setCurrentState(StateController.MuscleSelection)

  contentItem: ColumnLayout {
    id: layout

    spacing: 20

    Item {
      Layout.fillHeight: true
      Layout.fillWidth: true

      RowLayout {
        anchors.fill: parent

        SliderWithValues {
          id: timeSlider
          objectName: "timeSlider"

          readonly property int index: 0

          value: ParametersManager.currentTime
          from: 1
          to: ParametersManager.maxTime
          stepSize: 1
          titleText: "TIME"
          unit: "m:ss" // currentTime and maxTime are seconds, shown as m:ss

          fromString: Visual.Format.minutesSeconds(from)
          toValueString: Visual.Format.minutesSeconds(to)
          valueString: Visual.Format.minutesSeconds(value)

          onValueChanged: ParametersManager.setCurrentTime(value)
        }

        Separator {}

        SliderWithValues {
          id: powerSlider
          objectName: "powerSlider"

          readonly property int index: 1

          value: ParametersManager.currentPower
          from: 0.0
          to: 8.0
          stepSize: 0.1
          titleText: "POWER"
          unit: "W/cm^2"

          onValueChanged: ParametersManager.setCurrentPower(value)
        }

        Separator {}

        SliderWithValues {
          id: dutyCycleSlider
          objectName: "dutyCycleSlider"

          readonly property int index: 2

          value: ParametersManager.currentDutyCycle
          from: 0
          to: 100
          stepSize: 1
          titleText: "DUTY CYCLE"
          unit: "%"

          onValueChanged: ParametersManager.setCurrentDutyCycle(value)
        }

        Separator {}

        SliderWithValues {
          id: fluenceSlider
          objectName: "fluenceSlider"

          readonly property int index: 3

          value: ParametersManager.currentFluence
          from: 0.0
          to: 20.0
          stepSize: 1.0
          titleText: "FLUENCE"
          unit: "J/cm²"

          onValueChanged: ParametersManager.setCurrentFluence(value)
        }
      }
    }

    Item {
      Layout.fillWidth: true
      Layout.preferredHeight: 80

      RowLayout {
        id: bottomButtonsRow

        anchors.fill: parent

        spacing: WindowManager.baseMarginsSize

        Interactive.WideIconButton {
          Layout.fillWidth: true
          Layout.fillHeight: true

          source: "qrc:/icons/NewReset.svg"
          text: "Reset"
          filled: false

          onClicked: {
            // Reset Protocol values.
            ParametersManager.resetParameters();
          }
        }

        Interactive.WideIconButton {
          Layout.fillWidth: true
          Layout.fillHeight: true

          objectName: "startButton"
          source: "qrc:/icons/Play.svg"
          text: "Start procedure"

          onClicked: {
            StateController.setCurrentState(StateController.Procedure);
            ParametersManager.startOperation();
          }
        }
      }
    }
  }

  component Separator: Rectangle {
    Layout.alignment: Qt.AlignVCenter
    Layout.preferredHeight: 400
    Layout.preferredWidth: 1
    color: "#103948"
  }

  component SliderWithValues: Item {
    Layout.fillHeight: true
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignHCenter

    property alias value: innerSlider.value
    property alias from: innerSlider.from
    property alias to: innerSlider.to
    property alias stepSize: innerSlider.stepSize

    property alias unit: unit.text
    property alias titleText: title.text

    property string valueString: value
    property string fromString: from
    property string toValueString: to

    ColumnLayout {
      anchors.fill: parent

      spacing: 10

      Item {
        Layout.preferredHeight: 45
        Layout.fillWidth: true

        Visual.Text {
          id: valueText
          anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter

            leftMargin: 10
          }

          font.pixelSize: 35
          text: Number.isInteger(innerSlider.stepSize) ? valueString : innerSlider.value.toFixed(1)
        }

        Visual.Text {
          id: unit

          anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter

            rightMargin: 10
          }

          font.pixelSize: 20
          color: "#33A3AA"
        }
      }

      Visual.Text {
        id: toText

        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: 20

        font.pixelSize: 20
        color: "#8BEEF4"
        horizontalAlignment: Text.AlignHCenter
        text: toValueString
      }

      Interactive.GlowingSlider {
        id: innerSlider

        Layout.alignment: Qt.AlignHCenter
        Layout.fillHeight: true

        width: 40
      }

      Visual.Text {
        id: fromText

        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: 20

        font.pixelSize: 20
        color: "#286468"
        horizontalAlignment: Text.AlignHCenter
        text: fromString
      }

      Visual.Text {
        id: title

        Layout.alignment: Qt.AlignHCenter
        Layout.preferredHeight: 20

        font.pixelSize: 20
        horizontalAlignment: Text.AlignHCenter
      }
    }
  }
}
