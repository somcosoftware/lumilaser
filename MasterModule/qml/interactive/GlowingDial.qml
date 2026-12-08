import QtQuick
import QtQuick.Controls
import QtQuick.Shapes

// Procedure time dial, drawn with Shape paths. The glow is made of wider, faint strokes stacked
// under each arc, so it needs no blur pass.
Dial {
  id: root

  readonly property bool isFinished: root.position === 1

  readonly property color activeColor: root.isFinished ? "#26A45B" : "#6ffaff"
  readonly property color dotsColor: root.isFinished ? "#33A3AA" : "#6ffaff"
  readonly property color trackColor: "#0a2a3f"
  readonly property color haloColor: Qt.rgba(activeColor.r, activeColor.g, activeColor.b, 0.08)

  // Arc geometry: 306 degrees, open at the bottom (angles clockwise from 3 o'clock).
  // Not named startAngle: Dial already has a FINAL property of that name.
  readonly property real arcStart: -243
  readonly property real arcSpan: 306

  background: Item {}
  handle: Item {}

  // One stroke of the dial's arc, sized from the dial it is given.
  component ArcStroke: ShapePath {
    id: stroke

    property Item dial
    property real sweepAngle: 306

    fillColor: "transparent"
    capStyle: ShapePath.RoundCap

    PathAngleArc {
      centerX: stroke.dial ? stroke.dial.width / 2 : 0
      centerY: stroke.dial ? stroke.dial.height / 2 : 0
      radiusX: stroke.dial ? stroke.dial.width * 0.4 : 0
      radiusY: radiusX
      startAngle: -243
      sweepAngle: stroke.sweepAngle
    }
  }

  // Background track: soft dark edge under a solid stroke.
  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ArcStroke {
      dial: root
      strokeWidth: 37
      strokeColor: Qt.rgba(root.trackColor.r, root.trackColor.g, root.trackColor.b, 0.25)
    }

    ArcStroke {
      dial: root
      strokeWidth: 31
      strokeColor: Qt.rgba(root.trackColor.r, root.trackColor.g, root.trackColor.b, 0.35)
    }

    ArcStroke {
      dial: root
      strokeWidth: 25
      strokeColor: root.trackColor
    }
  }

  // Active arc: faint halo strokes, each narrower than the last, so their alpha adds up to a
  // glow that fades outwards, then the solid core stroke.
  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    visible: root.position > 0

    ArcStroke {
      dial: root
      sweepAngle: root.position * root.arcSpan
      strokeWidth: 35
      strokeColor: root.haloColor
    }

    ArcStroke {
      dial: root
      sweepAngle: root.position * root.arcSpan
      strokeWidth: 31
      strokeColor: root.haloColor
    }

    ArcStroke {
      dial: root
      sweepAngle: root.position * root.arcSpan
      strokeWidth: 27
      strokeColor: root.haloColor
    }

    ArcStroke {
      dial: root
      sweepAngle: root.position * root.arcSpan
      strokeWidth: 23
      strokeColor: root.haloColor
    }

    ArcStroke {
      dial: root
      sweepAngle: root.position * root.arcSpan
      strokeWidth: 19
      strokeColor: root.haloColor
    }

    ArcStroke {
      dial: root
      sweepAngle: root.position * root.arcSpan
      strokeWidth: 15
      strokeColor: root.activeColor
    }
  }

  // Inner dotted ring: 60 static dots, only their colour changes.
  Repeater {
    model: 60

    Rectangle {
      required property int index

      readonly property real angle: (root.arcStart + index / 59 * root.arcSpan) * Math.PI / 180
      readonly property real ringRadius: root.width * 0.32

      x: root.width / 2 + ringRadius * Math.cos(angle) - width / 2
      y: root.height / 2 + ringRadius * Math.sin(angle) - height / 2
      width: 2
      height: 2
      radius: 1
      color: root.dotsColor
    }
  }
}
