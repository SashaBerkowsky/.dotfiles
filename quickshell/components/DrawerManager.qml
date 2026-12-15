pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

Singleton {
  id: root

  readonly property string main: "mainDrawer"
  readonly property string power: "powerDrawer"
  readonly property string tooltip: "tooltipDrawer"

  property string current: ""
  property string screen: ""
  property var popup: null

  function open(name) {
    root.screen = Hyprland.focusedMonitor?.name ?? ""
    root.current = name
  }

  function close(name) {
    if (name === undefined || root.current === name)
      root.current = ""
  }

  function toggle(name) {
    if (root.current === name) root.close()
    else root.open(name)
  }

  onCurrentChanged: root.popup?.close()

  Connections {
    target: Hyprland
    function onFocusedWorkspaceChanged() { root.close() }
    // Opening the launcher (walker) closes any drawer.
    function onRawEvent(event) {
      if (event.name === "openlayer" && event.data.includes("walker")) root.close()
    }
  }

  IpcHandler {
    target: root.main
    function toggle(): void { root.toggle(root.main) }
    function open(): void { root.open(root.main) }
    function close(): void { root.close(root.main) }
  }

  IpcHandler {
    target: root.power
    function toggle(): void { root.toggle(root.power) }
    function open(): void { root.open(root.power) }
    function close(): void { root.close(root.power) }
  }

  IpcHandler {
    target: root.tooltip
    function toggle(): void { root.toggle(root.tooltip) }
    function open(): void { root.open(root.tooltip) }
    function close(): void { root.close(root.tooltip) }
  }
}
