import Quickshell
import Quickshell.Wayland
import QtQuick

Variants {
  model: Quickshell.screens

  PanelWindow {
    required property var modelData
    screen: modelData

    visible: DrawerManager.popup !== null
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-popup-dismisser"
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
      onPressed: DrawerManager.popup?.close()
    }
  }
}
