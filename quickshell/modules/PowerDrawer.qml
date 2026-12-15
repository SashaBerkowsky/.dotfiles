import Quickshell
import Quickshell.Io
import QtQuick
import qs.components
import qs.themes

Variants {
  model: Quickshell.screens

  Drawer {
    id: root
    name: DrawerManager.power
    drawerWidth: 170
    horizontalPadding: 12

    readonly property var actions: [
      { icon: "power_settings_new", label: "Poweroff", cmd: ["systemctl", "poweroff"] },
      { icon: "restart_alt",        label: "Reboot",   cmd: ["systemctl", "reboot"] },
      { icon: "logout",             label: "Logout",   cmd: ["sh", "-c", "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"] },
      { icon: "bedtime",            label: "Suspend",  cmd: ["systemctl", "suspend"] },
      { icon: "lock",               label: "Lock",     cmd: ["loginctl", "lock-session"] }
    ]

    anchors {
      top: true
      left: true
    }

    onDrawerClosed: list.currentIndex = 0

    function run(action) {
      proc.command = action.cmd
      proc.running = true
      DrawerManager.close()
    }

    Process { id: proc }

    DrawerList {
      id: list
      anchors.left: parent.left
      anchors.right: parent.right
      items: root.actions
      maxRows: root.actions.length
      onActivated: action => root.run(action)

      delegate: DrawerListRow {
        required property var modelData
        icon: modelData.icon
        text: modelData.label
        onClicked: root.run(modelData)
      }
    }
  }
}
