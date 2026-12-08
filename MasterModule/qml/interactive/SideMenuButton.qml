import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import visual as Visual

Button {
  id: root

  property alias pictogram: pictogram
  property alias description: description
  property bool isSelected: false
  property Component idleBackgroundItem: Component {
    Rectangle {
      radius: 12
      border.color: Qt.rgba(1, 1, 1, 0.25)
      border.width: 1
      gradient: Gradient {
        GradientStop {
          position: 0.0
          color: "#07191D"
        }
        GradientStop {
          position: 1.0
          color: "#05090A"
        }
      }
    }
  }

  Component {
    id: selectedBackground

    Rectangle {
      radius: 12
      color: "#1c2b37" // Deep blue background similar to the image

      layer.enabled: true
      layer.effect: MultiEffect {
        // Light cyan glow: a shadow with no offset.
        shadowEnabled: true
        shadowColor: "#62f0ff"
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
        shadowBlur: 0.4
        shadowScale: 1.02
        blurMax: 16
      }

      border.color: "#62f0ff"
      border.width: 1.5

      // Optional gradient to simulate depth
      gradient: Gradient {
        GradientStop {
          position: 0.0
          color: "#263746"
        }
        GradientStop {
          position: 1.0
          color: "#1c2b37"
        }
      }
    }
  }

  background: Loader {
    sourceComponent: root.isSelected ? selectedBackground : root.idleBackgroundItem
  }

  Column {
    anchors.centerIn: parent

    spacing: 30

    Image {
      id: pictogram

      anchors.horizontalCenter: parent.horizontalCenter
    }

    Item {
      id: textContainer

      anchors.horizontalCenter: parent.horizontalCenter

      height: description.implicitHeight
      width: description.implicitWidth

      Visual.Text {
        id: description

        color: root.isSelected ? "#B3F5FF" : "white"
      }

      // Glow effect applied on top of the text
      MultiEffect {
        anchors.fill: description

        source: description
        shadowEnabled: true
        shadowColor: "#80F0FF" // Slightly brighter neon blue
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
        shadowBlur: 1.0        // Amount of blur/glow
        shadowScale: 1.03      // Widens the halo, like Glow's spread
        blurMax: 24
        visible: root.isSelected
      }
    }
  }
}
