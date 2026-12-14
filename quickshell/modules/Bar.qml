import Quickshell // for PanelWindow
import QtQuick
import qs.components
import qs.themes

Scope {
  id: root
  property int barHeight: 30
  // Lines the left/right content up with the windows' outer gap.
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

        Workspaces {
          foreground: Theme.fg
          anchors.left: parent.left
          anchors.leftMargin: root.horizontalPadding
          anchors.verticalCenter: parent.verticalCenter
        }
        Clock {
          anchors.centerIn: parent
          color: Theme.fg
        }
      }
    }
  }
}
