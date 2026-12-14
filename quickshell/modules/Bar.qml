import Quickshell // for PanelWindow
import qs.components
import qs.themes

Scope {
  id: root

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

      implicitHeight: 30
      color: Theme.bg

      Workspaces{
        foreground: Theme.fg
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
      }
      Clock {
        anchors.centerIn: parent
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.fg
      }
    }
  }

}

