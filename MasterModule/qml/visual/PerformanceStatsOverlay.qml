import QtQuick
import AppControllers

Item {
  id: root

  // The GPU load is only available on some boards.
  readonly property bool hasGpu: systemInfo.gpuPercent !== -1

  SystemInfo {
    id: systemInfo
    enabled: true
  }

  Row {
    anchors {
      left: parent.left
      bottom: parent.bottom
    }
    spacing: 30

    Readout {
      label: root.hasGpu ? "CPU / GPU" : "CPU"
      text: systemInfo.percent + "%" + (root.hasGpu ? " / " + systemInfo.gpuPercent + "%" : "")
    }

    Readout {
      label: "FPS"
      text: systemInfo.fps
    }

    Readout {
      label: "Temp"
      text: systemInfo.cpuTemp + "°C"
    }
  }

  // A value with its label above it.
  component Readout: Text {
    id: readout

    property alias label: labelText.text

    width: 70
    color: "white"
    font.pixelSize: 24
    horizontalAlignment: Text.AlignRight

    Text {
      id: labelText

      anchors {
        right: parent.right
        bottom: parent.top
      }
      color: readout.color
      font: readout.font
    }
  }
}
