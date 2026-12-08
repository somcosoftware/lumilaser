import QtQuick as QtQuick
import visual as Visual
import AppControllers

QtQuick.Text {
  id: root

  // One of the keys of Fonts.families.
  property string face: "Poppins500"

  text: "Undefined Text"
  color: "white"
  font {
    family: Visual.Fonts.families[root.face]
    weight: QtQuick.Font.Medium
    pixelSize: WindowManager.fontSize
  }
  verticalAlignment: Text.AlignVCenter
}
