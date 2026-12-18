pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
  id: root

  // xdg-desktop-portal-hyprland publishes each active cast as a "xdg-desktop-portal-hyprland" PipeWire node
  readonly property var streams: Pipewire.nodes.values.filter(n => n.name === "xdg-desktop-portal-hyprland" && !n.isStream)
  readonly property bool active: root.streams.length > 0

  // Focus the app receiving the share (e.g. the browser running Meet), so it can be
  // stopped there. Stopping from here isn't possible: the portal has no "stop cast"
  // call, and cutting the stream leaves Firefox-based browsers presenting a frozen frame.
  function focusSharer() {
    if (!finder.running) finder.running = true
  }

  Process {
    id: finder
    command: [Quickshell.shellPath("scripts/share-window.sh"), "window"]
    stdout: StdioCollector { id: found }
    onExited: {
      const address = found.text.trim()
      if (address) Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address}" })`)
    }
  }
}
