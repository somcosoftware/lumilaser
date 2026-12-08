import QtQuick
import visual as Visual
import AppControllers

Item {
  id: root

  property int leftOffset: 0
  property int topOffset: 0

  readonly property int centerX: 640 - leftOffset
  readonly property int yPoint: 158 - topOffset

  // Offsets from (centerX, yPoint). The model faces the viewer, so the patient's left limbs are on
  // the right of the screen; the right limbs are the same outlines mirrored.
  readonly property list<var> polygons: buildPolygons()

  function buildPolygons() {
    const head = [[-40, -20], [-40, -104], [40, -104], [40, -20]];
    const chest = [[-65, 37], [-50, 14], [0, 0], [50, 14], [65, 37], [55, 170], [0, 210], [-55, 170]];
    const leftArm = [[58, 9], [100, 120], [145, 180], [165, 170], [93, 20]];
    const leftHip = [[62, 170], [15, 210], [4, 260], [20, 350], [72, 330], [80, 270]];
    const leftCalf = [[72, 360], [20, 360], [20, 410], [38, 475], [50, 475], [75, 450]];

    return [area("head", head), area("chest", chest), ...limbPair("Arm", leftArm), ...limbPair("Hip", leftHip), ...limbPair("Calf", leftCalf)];
  }

  function area(polygonName, offsets) {
    return {
      polygonName: polygonName,
      points: offsets.map(([dx, dy]) => ({
            x: root.centerX + dx,
            y: root.yPoint + dy
          }))
    };
  }

  function limbPair(limb, leftOffsets) {
    return [area("right" + limb, leftOffsets.map(([dx, dy]) => [-dx, dy])), area("left" + limb, leftOffsets)];
  }

  Repeater {
    model: root.polygons

    Visual.DottedShape {
      polygon: modelData.points
    }
  }

  MouseArea {
    objectName: "bodyPartArea"
    anchors.fill: parent
    hoverEnabled: true
    onClicked: mouse => {
      const mx = mouse.x;
      const my = mouse.y;

      for (let region of root.polygons) {
        if (pointInPolygon(mx, my, region.points)) {
          console.log("Clicked region:", region.polygonName);
          ParametersManager.setOperationBodyPart(region.polygonName);
          StateController.setCurrentState(StateController.MuscleSelection);
          break;
        }
      }
    }
  }

  function pointInPolygon(x, y, poly) {
    let inside = false;
    let j = poly.length - 1;
    for (let i = 0; i < poly.length; j = i++) {
      const xi = poly[i].x, yi = poly[i].y;
      const xj = poly[j].x, yj = poly[j].y;

      const intersect = ((yi > y) !== (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi);
      if (intersect)
        inside = !inside;
    }
    return inside;
  }
}
