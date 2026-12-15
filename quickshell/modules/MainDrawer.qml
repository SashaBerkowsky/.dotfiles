import Quickshell 
import Quickshell.Services.SystemTray
import QtQuick.Layouts
import QtQuick
import qs.components
import qs.themes

Scope {
  Drawer{
    id: root
    name: "mainDrawer"
    readonly property bool hasTrayItems: SystemTray.items.values.length > 0
    drawerWidth: 600
    onIsOpenChanged: if (!isOpen) calendar.reset()
    anchors {
      top: true
    }

    ColumnLayout
    {
      anchors.left: parent.left
      anchors.right: parent.right
      spacing: 8

      Calendar {
        id: calendar
        Layout.alignment: Qt.AlignLeft
        Layout.fillWidth: false
      }

      Rectangle {
        visible: root.hasTrayItems
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: tray.implicitWidth
        Layout.preferredHeight: 1
        color: Theme.border
      }

      Tray {
        id: tray
        visible: root.hasTrayItems
      }
    }
  }
}

