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
      side.reset()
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
          Layout.alignment: Qt.AlignTop
          Layout.fillWidth: false
        }

        DrawerTabs {
          id: side
          Layout.fillWidth: true
          Layout.alignment: Qt.AlignTop
          Layout.rightMargin: 8
          focus: true
          titles: ["Media", "Claude usage"]

          AudioIsland {
            id: audio
            focus: side.currentIndex === 0
          }

          Item {
            implicitHeight: usage.implicitHeight

            ClaudeUsage {
              id: usage
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              anchors.topMargin: 6
            }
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

