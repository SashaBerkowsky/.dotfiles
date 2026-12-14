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
    anchors {
      top: true
    }

    ColumnLayout
    {
      anchors.horizontalCenter: parent.horizontalCenter
      Layout.fillWidth: true
      spacing: 8

      Workspaces {
        foreground: Theme.fg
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

