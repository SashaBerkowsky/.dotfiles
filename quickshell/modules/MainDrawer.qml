import Quickshell 
import Quickshell.Services.SystemTray
import QtQuick.Layouts
import QtQuick
import qs.components
import qs.themes

Variants {
  model: Quickshell.screens

  Drawer {
    id: root
    name: DrawerManager.main
    readonly property bool hasTrayItems: SystemTray.items.values.length > 0
    drawerWidth: 600 + (calendar.cellSize - 32) * 7
    onDrawerClosed: {
      calendar.reset()
      audio.reset()
    }
    anchors {
      top: true
    }

    ColumnLayout
    {
      anchors.left: parent.left
      anchors.right: parent.right
      spacing: 8

      RowLayout {
        Layout.fillWidth: true
        spacing: 32

        Calendar {
          id: calendar
          targetHeight: side.implicitHeight + side.Layout.topMargin
          Layout.alignment: Qt.AlignTop
          Layout.fillWidth: false
        }

        ColumnLayout {
          id: side
          Layout.fillWidth: true
          Layout.alignment: Qt.AlignTop
          Layout.topMargin: 6
          Layout.rightMargin: 8
          spacing: 12

          AudioIsland {
            id: audio
            Layout.fillWidth: true
          }

          ClaudeUsage {
            Layout.topMargin: 6
            Layout.fillWidth: true
          }
        }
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

