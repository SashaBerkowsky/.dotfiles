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
      { label: "⏻ Poweroff", cmd: ["systemctl", "poweroff"] },
      { label: "   Reboot", cmd: ["systemctl", "reboot"] }
    ]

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

    ColumnLayout {
      anchors.left: parent.left
      anchors.right: parent.right
      spacing: 1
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

      Repeater {
        model: root.actions

        delegate: Rectangle {
          required property var modelData
          required property int index

          Layout.fillWidth: true
          Layout.preferredHeight: 36
          color: root.isSelected(index) ? Theme.selection : "transparent"

          Text {
            anchors.centerIn: parent
            font.family: Theme.fontFamily
            font.underline: root.isSelected(index)
            color: root.isSelected(index) ? Theme.fg : Theme.fgDim
            text: modelData.label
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
