import QtQuick
import qs.themes

Item {
  id: root
  property string drawer: "powerDrawer"
  readonly property bool active: DrawerManager.current === root.drawer

  implicitWidth: glyph.implicitWidth + 12
  implicitHeight: glyph.implicitHeight + 4

  Rectangle {
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    height: 2
    radius: 1
    width: root.active ? glyph.implicitWidth + 4 : 0
    color: glyph.color
    opacity: root.active ? 1 : 0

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
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: DrawerManager.current = root.active ? "" : root.drawer
  }
}
