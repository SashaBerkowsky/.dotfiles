import QtQuick
import QtQuick.Shapes
import qs.themes

Shape {
  id: root
  property real flareRadius: Theme.radius
  property real radius: Theme.radius
  property color fillColor: Theme.bg
  property color borderColor: Theme.border
  property real borderWidth: 1

  readonly property real f: flareRadius
  readonly property real r: radius
  readonly property real b: borderWidth / 2

  preferredRendererType: Shape.CurveRenderer

  ShapePath {
    fillColor: root.fillColor
    strokeColor: "transparent"
    startX: 0; startY: 0

    PathArc { x: root.f; y: root.f; radiusX: root.f; radiusY: root.f; direction: PathArc.Clockwise }
    PathLine { x: root.f; y: root.height - root.r }
    PathArc { x: root.f + root.r; y: root.height; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
    PathLine { x: root.width - root.f - root.r; y: root.height }
    PathArc { x: root.width - root.f; y: root.height - root.r; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
    PathLine { x: root.width - root.f; y: root.f }
    PathArc { x: root.width; y: 0; radiusX: root.f; radiusY: root.f; direction: PathArc.Clockwise }
    PathLine { x: 0; y: 0 }
  }

  ShapePath {
    fillColor: "transparent"
    strokeColor: root.borderWidth > 0 ? root.borderColor : "transparent"
    strokeWidth: root.borderWidth
    capStyle: ShapePath.FlatCap
    startX: 0; startY: -root.b

    PathArc { x: root.f + root.b; y: root.f; radiusX: root.f + root.b; radiusY: root.f + root.b; direction: PathArc.Clockwise }
    PathLine { x: root.f + root.b; y: root.height - root.r }
    PathArc { x: root.f + root.r; y: root.height - root.b; radiusX: root.r - root.b; radiusY: root.r - root.b; direction: PathArc.Counterclockwise }
    PathLine { x: root.width - root.f - root.r; y: root.height - root.b }
    PathArc { x: root.width - root.f - root.b; y: root.height - root.r; radiusX: root.r - root.b; radiusY: root.r - root.b; direction: PathArc.Counterclockwise }
    PathLine { x: root.width - root.f - root.b; y: root.f }
    PathArc { x: root.width; y: -root.b; radiusX: root.f + root.b; radiusY: root.f + root.b; direction: PathArc.Clockwise }
  }
}
