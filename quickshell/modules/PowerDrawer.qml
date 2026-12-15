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

    onShownChanged: {
      if (!root.shown)
        root.selectedIdx = 0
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
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: root.rowSpacing

        Repeater {
          model: root.actions

          delegate: Item {
            required property var modelData
            required property int index

            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight
            implicitWidth: rowContent.implicitWidth

            Row {
              id: rowContent
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              spacing: 6
              property color textColor: Theme.fg

              Behavior on textColor {
                ColorAnimation { duration: 180 }
              }

              Text {
                property real fill: root.isSelected(index) ? 1 : 0
                Behavior on fill {
                  NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }

                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.iconFontFamily
                font.pixelSize: 16
                font.variableAxes: { "wght": 500, "opsz": 20, "FILL": fill }
                color: rowContent.textColor
                text: modelData.icon
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: Theme.fontWeight
                font.underline: root.isSelected(index)
                color: rowContent.textColor
                text: modelData.label
              }
            }

            MouseArea {
              anchors.fill: parent
              anchors.leftMargin: -column.x
              anchors.rightMargin: -column.x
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
