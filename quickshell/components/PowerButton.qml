import QtQuick
import qs.themes

Item {
  id: root
  readonly property bool active: DrawerManager.current === DrawerManager.power

  implicitWidth: glyph.implicitWidth + 12
  implicitHeight: glyph.implicitHeight + 4

  // Full underline while active; a fainter one on hover hints at the click.
  Rectangle {
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    height: 2
    radius: 1
    width: root.active || mouse.containsMouse ? glyph.implicitWidth + 4 : 0
    color: glyph.color
    opacity: root.active ? 1 : mouse.containsMouse ? 0.45 : 0

    Behavior on width {
      NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
      NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
    }
  }

  Text {
    id: glyph
    anchors.centerIn: parent
    text: "λ"
    font.family: Theme.fontFamily
    font.bold: true
    font.pixelSize: 16
    color: root.active ? Qt.lighter(Theme.red, 1.3) : Theme.red
    scale: root.active ? 1.15 : 1

    Behavior on color {
      ColorAnimation { duration: 220 }
    }
    Behavior on scale {
      NumberAnimation { duration: 260; easing.type: Easing.OutBack }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: DrawerManager.toggle(DrawerManager.power)
  }
}
