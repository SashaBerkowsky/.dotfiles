import QtQuick
import qs.themes

// Base for the bar's "something is using X" icons (screen share, mic):
// fades in with an underline while `shown`, cross-fades to `hoverIcon` on hover,
// and bumps like the power button's λ when clicked.
Item {
  id: root

  property bool shown: false
  property string icon
  property string hoverIcon: root.icon
  property bool fill: true
  // Material Symbols draws some icons (e.g. "stop") garbled when filled
  property bool hoverFill: root.fill
  property color color: Theme.red

  signal clicked()

  readonly property bool hovered: mouse.containsMouse
  readonly property bool swaps: root.hoverIcon !== root.icon

  visible: opacity > 0
  opacity: root.shown ? 1 : 0
  implicitWidth: base.implicitWidth + 8
  implicitHeight: base.implicitHeight + 4

  Behavior on opacity { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

  Item {
    id: glyphs
    anchors.fill: parent
    property bool bumped: false
    property color tint: glyphs.bumped || (root.hovered && !root.swaps) ? Qt.lighter(root.color, 1.3) : root.color
    scale: glyphs.bumped ? 1.15 : 1

    Behavior on tint { ColorAnimation { duration: 220 } }
    Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }

    Timer {
      id: settle
      interval: 260
      onTriggered: glyphs.bumped = false
    }

    Text {
      id: base
      anchors.centerIn: parent
      text: root.icon
      color: glyphs.tint
      font.family: Theme.iconFontFamily
      font.pixelSize: 16
      font.variableAxes: root.fill ? { "wght": 500, "opsz": 20, "FILL": 1 } : { "wght": 500, "opsz": 20 }
      readonly property bool away: root.hovered && root.swaps
      opacity: base.away ? 0 : 1
      scale: base.away ? 0.6 : 1

      Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
      Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack } }
    }

    Text {
      id: alt
      anchors.centerIn: parent
      visible: root.swaps
      text: root.hoverIcon
      color: glyphs.tint
      font.family: Theme.iconFontFamily
      font.pixelSize: 16
      font.variableAxes: root.hoverFill ? { "wght": 500, "opsz": 20, "FILL": 1 } : { "wght": 500, "opsz": 20 }
      opacity: root.hovered ? 1 : 0
      scale: root.hovered ? 1 : 0.6

      Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
      Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutBack } }
    }
  }

  // same underline as the Tooltip buttons, grown in when shown
  Rectangle {
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    height: 2
    radius: 1
    width: root.shown ? base.implicitWidth : 0
    color: glyphs.tint

    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    enabled: root.shown
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      glyphs.bumped = true
      settle.restart()
      root.clicked()
    }
  }
}
