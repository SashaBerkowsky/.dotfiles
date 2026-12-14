import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.themes

PanelWindow {
  id: root
  property bool isOpen: false
  property string name: "drawer"
  property int drawerWidth: 320
  property int verticalPadding: 24
  property int horizontalPadding: 24
  property int borderWidth: 1
  property int flareRadius: Theme.radius
  property int radius: Theme.radius
  // Take the keyboard while open (for drawers driven by keys, e.g. menus).
  property bool grabsKeyboard: true

  readonly property int targetHeight: contentContainer.childrenRect.height + root.verticalPadding

  // Drawers anchored to a screen edge line their body up with the window gap;
  // the shadow on that side would be off-screen anyway, so no room is reserved.
  readonly property bool edgeLeft: root.anchors.left && !root.anchors.right
  readonly property bool edgeRight: root.anchors.right && !root.anchors.left
  readonly property int edgeInset: Theme.gapsOut - root.flareRadius
  readonly property int panelX: root.edgeLeft ? root.edgeInset : Theme.shadowSize
  readonly property int panelRightPad: root.edgeRight ? root.edgeInset : Theme.shadowSize

  property real progress: root.isOpen ? 1 : 0
  Behavior on progress {
    NumberAnimation {
      duration: 300
      easing.type: Easing.OutCubic
    }
  }

  visible: root.isOpen || root.progress > 0
  color: "transparent"
  exclusiveZone: 0
  WlrLayershell.namespace: "qs-drawer-" + root.name
  WlrLayershell.keyboardFocus: root.grabsKeyboard && root.isOpen
      ? WlrKeyboardFocus.Exclusive
      : WlrKeyboardFocus.None

  implicitWidth: root.panelX + root.drawerWidth + root.flareRadius * 2 + root.panelRightPad
  implicitHeight: Math.max(1, root.targetHeight + Theme.shadowSize)

  mask: Region { item: panel }

  // Only one drawer open at a time: opening this one closes whichever was open.
  onIsOpenChanged: {
    if (root.isOpen)
      DrawerManager.current = root.name
    else if (DrawerManager.current === root.name)
      DrawerManager.current = ""
  }

  Connections {
    target: DrawerManager
    function onCurrentChanged() {
      if (DrawerManager.current !== root.name)
        root.isOpen = false
    }
  }

  IpcHandler {
    id: ipc
    target: root.name

    function toggle(): void { root.isOpen = !root.isOpen }
    function open(): void { root.isOpen = true }
    function close(): void { root.isOpen = false }
  }

  Item {
    id: panel
    x: root.panelX
    y: -(1 - root.progress) * (root.targetHeight + Theme.shadowSize)
    width: root.drawerWidth + root.flareRadius * 2
    height: root.targetHeight


    layer.enabled: true
    layer.effect: Shadow {}

    DrawerShape {
      anchors.fill: parent
      flareRadius: root.flareRadius
      radius: root.radius
      borderWidth: root.borderWidth
    }

    FocusScope {
      id: contentContainer
      focus: root.isOpen
      // Keys the content doesn't handle bubble up here and close the drawer
      // (Esc included). Bare modifiers are ignored so combos like Shift+Tab
      // still reach the content.
      Keys.onPressed: event => {
        const modifiers = [Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_AltGr,
                           Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_CapsLock]
        if (modifiers.includes(event.key))
          return
        root.isOpen = false
        event.accepted = true
      }
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.topMargin: root.verticalPadding / 2
      anchors.leftMargin: root.flareRadius + root.horizontalPadding
      anchors.rightMargin: root.flareRadius + root.horizontalPadding
    }
  }

  default property alias content: contentContainer.data
}
