import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

MouseArea {
  id: root
  required property SystemTrayItem modelData

  Accessible.role: Accessible.Button
  Accessible.name: modelData.tooltipTitle || modelData.title || "System tray item"

  Layout.preferredWidth: 24
  Layout.preferredHeight: 24
  acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

  function findWindow() {
    const keys = [root.modelData.id, root.modelData.title, root.modelData.tooltipTitle]
        .filter(k => k)
        .map(k => k.toLowerCase())
    for (const window of Hyprland.toplevels.values) {
      const classes = [window.wayland?.appId, window.lastIpcObject?.class, window.lastIpcObject?.initialClass]
          .filter(c => c)
          .map(c => c.toLowerCase())
      for (const c of classes)
        for (const k of keys)
          if (c === k || (c.length >= 3 && (k.includes(c) || c.includes(k))))
            return window
    }
    return null
  }

  function focusOrOpen() {
    const window = root.findWindow()
    if (window) {
      const address = window.address.startsWith("0x") ? window.address : "0x" + window.address
      Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address}" })`)
    }
    else
      root.modelData.activate()
  }

  onClicked: mouse => {
    if (mouse.button === Qt.LeftButton) {
      if (root.modelData.onlyMenu && root.modelData.hasMenu)
        menu.open()
      else {
        root.focusOrOpen()
        DrawerManager.current = ""
      }
    } else if (mouse.button === Qt.RightButton) {
      if (root.modelData.hasMenu)
        menu.open()
    } else if (mouse.button === Qt.MiddleButton) {
      root.modelData.secondaryActivate()
    }
  }

  IconImage {
    anchors.centerIn: parent
    source: root.modelData.icon
    implicitSize: 16
  }

  TrayMenu {
    id: menu
    menu: root.modelData.menu
    anchorItem: root
  }
}
