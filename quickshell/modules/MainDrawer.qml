import Quickshell 
import QtQuick.Layouts
import QtQuick
import qs.components
import qs.themes

Scope {
  Drawer{
    id: root
    name: "mainDrawer"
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
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.border
      }

      Tray {}
    }
  }
}

