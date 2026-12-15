pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
  id: root
  property bool open: false
  readonly property var command: ["walker", "-m", "desktopapplications"]

  function launch() {
    Quickshell.execDetached(root.command)
  }

  Connections {
    target: Hyprland

    function onRawEvent(event) {
      if (event.data !== "walker") return
      if (event.name === "openlayer") root.open = true
      else if (event.name === "closelayer") root.open = false
    }
  }
}
