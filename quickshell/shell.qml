import Quickshell // for PanelWindow
import QtQuick // for Text, Row
import Quickshell.Hyprland
import Quickshell.Services.SystemTray // for SystemTray
import Quickshell.Widgets // for IconImage
import QtQuick // for Row, MouseArea

PanelWindow {
  anchors {
    top: true
    left: true
    right: true
  }

  implicitHeight: 25
  Row {
    anchors.centerIn: parent
    spacing: 8

    Repeater {
      model: Hyprland.workspaces

      Text {
        required property var modelData
        text: modelData.name ?? modelData.id
      }
    }
  }
  Row {
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.rightMargin: 12
    spacing: 6

    Repeater {
      model: SystemTray.items

      IconImage {
        required property var modelData
        implicitSize: 20
        source: modelData.icon

        MouseArea {
          anchors.fill: parent
          acceptedButtons: Qt.LeftButton | Qt.RightButton
          onClicked: event => {
            if (event.button === Qt.LeftButton) {
              modelData.activate()
            }
          }
        }
      }
    }
  }
}

