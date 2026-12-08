import QtQuick
import QtQuick.Layouts
import visual as Visual

Item {
  id: root

  property string operationName: ""
  property string operationDate: ""
  property int time: 0
  property real power: 0.0
  property int dutyCycle: 0
  property real fluence: 0.0
  // History only: the procedure was stopped early and `time` is the time delivered.
  property bool stopped: false
  // History records are smaller and have a header; the procedure screen has more separators.
  property bool isHistory: false

  Rectangle {
    anchors.fill: parent

    radius: 12

    border {
      width: 1
      color: "#123F49"
    }

    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: "#1A4690D4"
      }
      GradientStop {
        position: 0.224
        color: "#1A6EBFF4"
      }
      GradientStop {
        position: 1.0
        color: "#1AA5EFFF"
      }
    }

    ColumnLayout {
      anchors {
        fill: parent

        leftMargin: 20
        rightMargin: 20
      }

      ParameterValueWithTitle {
        objectName: "recordHeader"
        title: root.operationName
        status: root.stopped ? "Stopped" : ""
        value: root.operationDate

        visible: root.isHistory
      }

      Separator {
        visible: root.isHistory
      }

      ParameterValueWithTitle {
        objectName: "timeValue"
        title: "TIME"
        value: Visual.Format.minutesSeconds(root.time)
      }

      Separator {
        visible: !root.isHistory
      }

      ParameterValueWithTitle {
        objectName: "powerValue"
        title: "POWER"
        value: Visual.Format.oneDecimal(root.power) + " W / cm^2"
      }

      Separator {
        visible: !root.isHistory
      }

      ParameterValueWithTitle {
        objectName: "dutyCycleValue"
        title: "DUTY CYCLE"
        value: root.dutyCycle + "%"
      }

      Separator {
        visible: !root.isHistory
      }

      ParameterValueWithTitle {
        objectName: "fluenceValue"
        title: "FLUENCE"
        value: Visual.Format.oneDecimal(root.fluence) + " J / cm^2"
      }
    }
  }

  component ParameterValueWithTitle: Item {
    property alias title: titleText.text
    property alias value: valueText.text
    property alias status: statusText.text

    Layout.fillHeight: true
    Layout.fillWidth: true

    Visual.Text {
      id: titleText

      anchors {
        left: parent.left
        verticalCenter: parent.verticalCenter
      }

      font.pixelSize: root.isHistory ? 20 : 24
    }

    Visual.Text {
      id: statusText

      anchors {
        left: titleText.right
        verticalCenter: parent.verticalCenter

        leftMargin: 16
      }

      visible: text !== ""
      text: ""
      color: "#E36444" // same as the Stop button
      font.pixelSize: titleText.font.pixelSize
    }

    Visual.Text {
      id: valueText

      anchors {
        right: parent.right
        verticalCenter: parent.verticalCenter
      }

      font.pixelSize: root.isHistory ? 20 : 40
    }
  }

  component Separator: Rectangle {
    Layout.preferredHeight: 1
    Layout.fillWidth: true

    gradient: Gradient {
      GradientStop {
        position: 0.0
        color: "#103948"
      }
      GradientStop {
        position: 1.0
        color: "#2C383C"
      }
    }
  }
}
