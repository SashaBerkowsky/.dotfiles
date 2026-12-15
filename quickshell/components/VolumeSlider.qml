import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

RowLayout {
  id: root
  property var node
  property string icon
  property string mutedIcon
  property bool selected: false
  readonly property bool muted: root.node?.audio?.muted ?? false
  readonly property real volume: Audio.volume(root.node)

  spacing: 10

  Text {
    text: root.muted ? root.mutedIcon : root.icon
    color: root.muted ? Theme.fgDim : Theme.fg
    font.family: Theme.iconFontFamily
    font.pixelSize: 18

    MouseArea {
      anchors.fill: parent
      anchors.margins: -4
      cursorShape: Qt.PointingHandCursor
      onClicked: Audio.toggleMute(root.node)
    }
  }

  Item {
    id: track
    Layout.fillWidth: true
    implicitHeight: 18

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width
      height: 6
      radius: 3
      color: Theme.bgHighlight

      Rectangle {
        id: fill
        width: parent.width * root.volume
        height: parent.height
        radius: 3
        color: root.muted ? Theme.fgDim : Theme.blue
        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 150 } }
      }

      Rectangle {
        width: 14
        height: 14
        radius: 7
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(parent.width - width, fill.width - width / 2))
        color: Theme.fg
        border.width: 2
        border.color: root.selected ? Theme.selection : Theme.bg
        Behavior on border.color { ColorAnimation { duration: 160 } }
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onPressed: mouse => Audio.setVolume(root.node, mouse.x / width)
      onPositionChanged: mouse => { if (pressed) Audio.setVolume(root.node, mouse.x / width) }
      onWheel: wheel => Audio.setVolume(root.node, root.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
    }
  }

  Text {
    Layout.preferredWidth: 34
    horizontalAlignment: Text.AlignRight
    text: root.muted ? "Muted" : Math.round(root.volume * 100) + "%"
    color: Theme.fgDim
    font.family: Theme.fontFamily
    font.weight: Theme.fontWeight
    font.pixelSize: Theme.fontSizeSmall
    font.features: { "tnum": 1 }
  }
}
