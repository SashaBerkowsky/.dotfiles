import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.themes

Scope {
  Drawer {
    id: root
    name: "powerDrawer"
    drawerWidth: 125
    horizontalPadding: root.borderWidth
    property int selectedIdx: 0

    readonly property var actions: [
      { icon: "power_settings_new", label: "Poweroff", cmd: ["systemctl", "poweroff"] },
      { icon: "restart_alt",        label: "Reboot",   cmd: ["systemctl", "reboot"] },
      { icon: "logout",             label: "Logout",   cmd: ["sh", "-c", "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"] },
      { icon: "bedtime",            label: "Suspend",  cmd: ["systemctl", "suspend"] },
      { icon: "lock",               label: "Lock",     cmd: ["loginctl", "lock-session"] }
    ]

    readonly property int rowHeight: 28
    readonly property int rowSpacing: 0

    anchors {
      top: true
      left: true
    }

    function isSelected(idx) {
      return root.selectedIdx === idx
    }

    function runSelected() {
      proc.command = root.actions[root.selectedIdx].cmd
      proc.running = true
      root.isOpen = false
    }

    Process { id: proc }

    Item {
      anchors.left: parent.left
      anchors.right: parent.right
      implicitHeight: column.implicitHeight
      focus: true

      Keys.onTabPressed: event => {
        root.selectedIdx = (root.selectedIdx + 1) % root.actions.length
        event.accepted = true
      }

      Keys.onBacktabPressed: event => {
        root.selectedIdx = (root.selectedIdx - 1 + root.actions.length) % root.actions.length
        event.accepted = true
      }

      Keys.onReturnPressed: root.runSelected()
      Keys.onEnterPressed: root.runSelected()

      // One highlight shared by all rows, sliding to the selected one.
      Rectangle {
        width: parent.width
        height: root.rowHeight
        y: root.selectedIdx * (root.rowHeight + root.rowSpacing)
        color: Theme.selection

        Behavior on y {
          NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
      }

      ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: root.rowSpacing

        Repeater {
          model: root.actions

          delegate: Item {
            required property var modelData
            required property int index

            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            Row {
              id: rowContent
              anchors.centerIn: parent
              spacing: 6
              property color textColor: root.isSelected(index) ? Theme.fg : Theme.fgDim

              Behavior on textColor {
                ColorAnimation { duration: 180 }
              }

              // Material Symbols renders the icon from its ligature name.
              Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.iconFontFamily
                color: rowContent.textColor
                text: modelData.icon
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.fontFamily
                font.underline: root.isSelected(index)
                color: rowContent.textColor
                text: modelData.label
              }
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              onEntered: root.selectedIdx = index
              onClicked: {
                root.selectedIdx = index
                root.runSelected()
              }
            }
          }
        }
      }
    }
  }
}
