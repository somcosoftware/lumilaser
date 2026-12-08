import QtQuick
import QtQuick.Layouts
import arranging as Arranging
import interactive as Interactive
import visual as Visual
import AppControllers

Arranging.BaseBackground {
  id: root
  objectName: "procedureView"

  title.text: "Ongoing procedure"
  showBackButton: false

  contentItem: Item {
    id: page

    // True after "Stop procedure": not a completed run, so no "Done!" and no check icon.
    property bool stopped: false
    readonly property bool ended: dial.isFinished || stopped

    ColumnLayout {
      anchors.fill: parent

      spacing: 20

      Item {
        Layout.fillHeight: true
        Layout.fillWidth: true

        RowLayout {
          anchors.fill: parent

          Item {
            Layout.fillHeight: true
            Layout.preferredWidth: 550

            Interactive.GlowingDial {
              id: dial
              objectName: "procedureDial"

              anchors {
                fill: parent
                margins: 40
              }

              from: 0
              to: ParametersManager.currentTime
              value: ParametersManager.currentTime - timer.countdownSeconds
              enabled: false

              onIsFinishedChanged: {
                if (isFinished) {
                  ParametersManager.endOperation();
                }
              }

              Column {
                anchors.centerIn: parent

                Visual.Text {
                  anchors.horizontalCenter: parent.horizontalCenter

                  face: "Poppins300"
                  font.pixelSize: 20
                  text: dial.isFinished ? "Done!" : page.stopped ? "Stopped" : "Time Remaining"
                }

                Visual.Text {
                  anchors.horizontalCenter: parent.horizontalCenter

                  face: "Poppins800"
                  font.pixelSize: 58
                  // Padded to mm:ss.
                  text: Visual.Format.minutesSeconds(Math.ceil(timer.countdownSeconds)).padStart(5, "0")
                }
              }

              Image {
                id: timerIcon

                anchors {
                  horizontalCenter: parent.horizontalCenter
                  bottom: parent.bottom

                  bottomMargin: 55
                }

                source: dial.isFinished ? "qrc:/icons/CheckCircle.svg" : "qrc:/icons/TimeDial.svg"
              }
            }
          }

          Visual.ParametersTile {
            objectName: "procedureParameters"

            Layout.fillWidth: true
            Layout.fillHeight: true

            time: ParametersManager.currentTime
            power: ParametersManager.currentPower
            dutyCycle: ParametersManager.currentDutyCycle
            fluence: ParametersManager.currentFluence
          }
        }
      }

      Item {
        Layout.preferredHeight: 100
        Layout.fillWidth: true

        // While running: "Stop" (aborts, logged as stopped) and "Finish now" (fast-forwards
        // the dial to the end, so the run completes with "Done!"). Once ended: "Reset".
        RowLayout {
          anchors.centerIn: parent

          // Narrower than the page, so the Somco logo (Service long-press) stays clear.
          width: 840
          height: 80

          spacing: WindowManager.baseMarginsSize
          visible: !page.ended && !finishAnimation.running

          Interactive.WideIconButton {
            id: stopButton
            objectName: "stopButton"

            Layout.fillWidth: true
            Layout.fillHeight: true

            source: "qrc:/icons/NewStop.svg"
            text: "Stop"
            filled: false

            onClicked: {
              page.stopped = true;
              ParametersManager.stopOperation(ParametersManager.currentTime - timer.countdownSeconds);
              timer.stop();
            }
          }

          Interactive.WideIconButton {
            id: finishButton
            objectName: "finishButton"

            Layout.fillWidth: true
            Layout.fillHeight: true

            source: "qrc:/icons/Finish.svg"
            text: "Finish now"

            onClicked: {
              timer.stop();
              finishAnimation.start();
            }
          }
        }

        Interactive.WideIconButton {
          id: resetButton
          objectName: "resetButton"

          anchors.centerIn: parent

          width: 600
          height: 80

          source: "qrc:/icons/NewReset.svg"
          text: "Reset"
          filled: false
          visible: page.ended

          onClicked: {
            if (StateController.usePredefined) {
              StateController.setCurrentState(StateController.PreDefinedProcedureAdjustParameters);
            } else {
              StateController.setCurrentState(StateController.CustomProcedureAdjustParameters);
            }
          }
        }
      }
    }

    // Runs the remaining time down in a short sweep; the dial then reaches the end
    // and reports a completed run (onIsFinishedChanged).
    NumberAnimation {
      id: finishAnimation

      target: timer
      property: "countdownSeconds"
      to: 0
      duration: 1200
      easing.type: Easing.InOutCubic
    }

    Timer {
      id: timer

      // real, so the "Finish now" sweep moves the dial smoothly.
      property real countdownSeconds: ParametersManager.currentTime

      running: true
      repeat: true

      onTriggered: {
        if (countdownSeconds <= 0) {
          timer.stop();
          return;
        }
        countdownSeconds = Math.max(countdownSeconds - 1, 0);
      }

      onRunningChanged: {
        ParametersManager.setLedPower(running);
      }
    }
  }
}
