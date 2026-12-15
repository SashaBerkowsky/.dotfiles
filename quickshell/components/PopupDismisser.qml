import Quickshell
import Quickshell.Wayland
import QtQuick

Variants {
  model: Quickshell.screens

  PanelWindow {
    required property var modelData
    screen: modelData

    visible: DrawerManager.current !== "" || DrawerManager.popup !== null
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.namespace: "qs-focus-guard"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    MouseArea {
      anchors.fill: parent
      acceptedButtons: Qt.AllButtons
      hoverEnabled: true
      onPressed: {
        if (DrawerManager.popup)
          DrawerManager.popup.close()
        else
          DrawerManager.close()
      }
    }
  }
}
