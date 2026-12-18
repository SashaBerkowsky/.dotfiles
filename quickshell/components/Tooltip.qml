import QtQuick
import qs.services
import qs.themes

Row {
  id: root
  property color color: Theme.fg

  spacing: 2

  MicIndicator {}
  ScreenShareIndicator {}

  Repeater {
    model: [
      { view: "search", icon: "search" },
      { view: "bluetooth", icon: Connectivity.bluetoothIcon },
      { view: "network", icon: Connectivity.networkIcon },
      { view: "notifications", icon: Notifications.icon }
    ]

    delegate: Item {
      id: button
      required property var modelData
      readonly property bool isSearch: modelData.view === "search"
      readonly property bool active: isSearch ? Launcher.open : TooltipManager.activeView === modelData.view

      implicitWidth: glyph.implicitWidth + 8
      implicitHeight: glyph.implicitHeight + 4

      Text {
        id: glyph
        anchors.centerIn: parent
        text: button.modelData.icon
        color: button.active ? Theme.blue : root.color
        font.family: Theme.iconFontFamily
        font.pixelSize: 16
        font.variableAxes: { "wght": 500, "opsz": 20, "FILL": button.active ? 1 : 0 }

        Behavior on color { ColorAnimation { duration: 180 } }
      }

      // Full underline while active; a fainter one on hover hints at the click.
      Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        height: 2
        radius: 1
        width: button.active || mouse.containsMouse ? glyph.implicitWidth : 0
        color: button.active ? glyph.color : Theme.blue
        opacity: button.active ? 1 : mouse.containsMouse ? 0.45 : 0

        Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
      }

      MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (!button.isSearch) {
            TooltipManager.toggle(button.modelData.view)
            return
          }
          DrawerManager.close()
          Launcher.launch()
        }
      }
    }
  }
}
