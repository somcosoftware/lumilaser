import QtQuick

Canvas {
  id: root

  // Example body part polygon
  property var polygon

  anchors.fill: parent

  onPaint: {
    var ctx = getContext("2d");
    ctx.clearRect(0, 0, width, height);

    function drawPolygon(points, fill, stroke) {
      ctx.beginPath();
      ctx.moveTo(points[0].x, points[0].y);
      for (var i = 1; i < points.length; ++i) {
        ctx.lineTo(points[i].x, points[i].y);
      }
      ctx.closePath();

      if (fill) {
        ctx.fillStyle = fill;
        ctx.fill();
      }

      if (stroke) {
        ctx.lineWidth = 2;
        ctx.setLineDash([2, 2]);
        ctx.strokeStyle = stroke;
        ctx.stroke();
      }
    }

    // Fill with transparent black
    drawPolygon(root.polygon, "rgba(0, 0, 0, 0.5)", null);

    // Stroke with dotted cyan line
    drawPolygon(root.polygon, null, "#00FFFF");
  }

  onVisibleChanged: requestPaint()
  Component.onCompleted: requestPaint()
}
