pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root
  readonly property string drawer: "tooltipDrawer"
  readonly property bool isOpen: DrawerManager.current === root.drawer
  property string view: "network"
  property string pendingView: ""
  readonly property string activeView: root.pendingView !== "" ? root.pendingView : root.isOpen ? root.view : ""

  function toggle(view) {
    if (root.isOpen) {
      root.pendingView = root.view === view ? "" : view
      DrawerManager.current = ""
      return
    }
    if (root.pendingView !== "") {
      root.pendingView = view
      return
    }
    root.view = view
    DrawerManager.current = root.drawer
  }

  function reopen() {
    if (root.pendingView === "") return
    const view = root.pendingView
    root.pendingView = ""
    if (DrawerManager.current !== "") return
    root.view = view
    DrawerManager.current = root.drawer
  }

  Connections {
    target: DrawerManager
    function onCurrentChanged() {
      if (DrawerManager.current !== "" && DrawerManager.current !== root.drawer)
        root.pendingView = ""
    }
  }

  IpcHandler {
    target: "tooltip"
    function toggle(view: string): void { root.toggle(view) }
  }
}
