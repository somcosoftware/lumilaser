import QtQuick
import visual as Visual

Item {
  id: root

  property alias source: buttonImage.source
  property alias text: buttonText.text
  property alias color: filledBackground.color

  property bool filled: true
  property int radius: 15

  signal clicked

  Rectangle {
    id: filledBackground

    anchors.fill: parent

    color: root.enabled ? "#33A3AA" : "gray"
    radius: root.radius
    visible: root.filled
  }

  Rectangle {
    id: borderBackground

    anchors.fill: parent

    color: "transparent"
    border {
      width: 2
      color: "#27635F"
    }

    radius: root.radius
    visible: !root.filled
  }

  Row {
    anchors.centerIn: parent

    spacing: 8

    Image {
      id: buttonImage
    }

    Visual.Text {
      id: buttonText

      anchors.verticalCenter: parent.verticalCenter

      font.pixelSize: 26
    }
  }

  // Tests click this MouseArea ("<objectName>MouseArea"): the root is a plain Item.
  MouseArea {
    objectName: root.objectName ? root.objectName + "MouseArea" : ""
    anchors.fill: parent

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onClicked: root.clicked()
  }
}
