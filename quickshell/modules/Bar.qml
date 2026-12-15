import Quickshell
import QtQuick
import qs.components
import qs.themes

Scope {
  id: root
  property int barHeight: 30
  property int horizontalPadding: Theme.gapsOut

  Variants {
    model: Quickshell.screens
    PanelWindow {
      required property var modelData
      screen: modelData

      anchors {
        top: true
        left: true
        right: true
      }

      implicitHeight: root.barHeight + Theme.shadowSize
      exclusiveZone: root.barHeight
      color: "transparent"
      mask: Region { item: bar }

      Rectangle {
        id: bar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.barHeight
        color: Theme.bg

        layer.enabled: true
        layer.effect: Shadow {}

        PowerButton {
          id: powerButton
          anchors.left: parent.left
          anchors.leftMargin: root.horizontalPadding
          anchors.verticalCenter: parent.verticalCenter
        }
        Workspaces {
          foreground: Theme.fg
          anchors.left: powerButton.right
          anchors.leftMargin: 8
          anchors.verticalCenter: parent.verticalCenter
        }
        ActiveWindow {
          anchors.centerIn: parent
          color: Theme.fg
        }
        Tooltip {
          color: Theme.fg
          anchors.right: clock.left
          anchors.rightMargin: 12
          anchors.verticalCenter: parent.verticalCenter
        }
        Clock {
          id: clock
          color: Theme.fg
          anchors.right: parent.right
          anchors.rightMargin: root.horizontalPadding
          anchors.verticalCenter: parent.verticalCenter
        }
      }
    }
  }
}
