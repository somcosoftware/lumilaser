pragma Singleton
import QtQuick

// The Poppins faces, loaded once. Visual.Text picks one by name.
QtObject {
  readonly property FontLoader light: FontLoader {
    source: "qrc:/fonts/Poppins-Light.ttf"
  }
  readonly property FontLoader regular: FontLoader {
    source: "qrc:/fonts/Poppins-Regular.ttf"
  }
  readonly property FontLoader medium: FontLoader {
    source: "qrc:/fonts/Poppins-Medium.ttf"
  }
  readonly property FontLoader extraBold: FontLoader {
    source: "qrc:/fonts/Poppins-ExtraBold.ttf"
  }

  readonly property var families: ({
      Poppins300: light.name,
      Poppins400: regular.name,
      Poppins500: medium.name,
      Poppins800: extraBold.name
    })
}
