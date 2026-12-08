import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects

Slider {
  id: root

  from: 0
  to: 30
  value: 0
  orientation: Qt.Vertical

  topPadding: 0
  bottomPadding: 0

  background: Rectangle {
    x: root.leftPadding + (root.availableWidth - width) / 2

    width: 30
    height: parent.height

    radius: 2
    color: "#0C2D34"

    Item {
      width: parent.width
      height: (1 - root.visualPosition) * parent.height

      y: parent.height - height + 2 // + 2 To hide top glow.

      Rectangle {
        id: glowingRect

        anchors.centerIn: parent

        width: 30
        height: parent.height

        color: "white"
        radius: 2
        visible: false  // We'll show the glow instead
      }

      MultiEffect {
        anchors.fill: glowingRect

        source: glowingRect
        shadowEnabled: true
        shadowColor: "#A0F4FF"
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
        shadowBlur: 0.5
        shadowScale: 1.05
        blurMax: 12
        // Side padding only: the glow must not show above the handle or below the track.
        autoPaddingEnabled: false
        paddingRect: Qt.rect(16, 0, 16, 0) // left, top, right, bottom
      }
    }
  }

  handle: Item {
    x: root.leftPadding + (root.availableWidth - width) / 2
    y: root.topPadding + (root.visualPosition) * (root.availableHeight - height)

    implicitWidth: 120
    implicitHeight: 45

    clip: true

    Rectangle {
      id: background

      anchors.fill: parent

      radius: height / 2
      color: "#001820"  // Dark base
    }

    // Faint white glow spreading from the lower half of the handle.
    MultiEffect {
      anchors.fill: overlay

      source: overlay
      blurEnabled: true
      blur: 1.0
      blurMax: 48
      opacity: 0.6
      visible: root.value > root.from // Hidden at the minimum, whatever the range starts at.
    }

    Rectangle {
      id: overlay

      anchors {
        top: parent.verticalCenter
        bottom: parent.bottom
        horizontalCenter: parent.horizontalCenter
      }

      width: 30

      color: "#FFFFFF"
      visible: false // The MultiEffect above shows it instead
    }

    Rectangle {
      id: border

      anchors.fill: parent

      radius: height / 2
      border.color: "#A0F4FF"
      border.width: 1.5
      color: "transparent"
    }
  }
}
