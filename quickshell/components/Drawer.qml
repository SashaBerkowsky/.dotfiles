import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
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
  property bool grabsKeyboard: true

  readonly property int targetHeight: contentContainer.childrenRect.height + root.verticalPadding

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

  readonly property bool shown: root.isOpen || root.progress > 0
  visible: true
  color: "transparent"
  exclusiveZone: 0
  WlrLayershell.namespace: "qs-drawer-" + root.name
  WlrLayershell.layer: WlrLayer.Overlay
  property bool refocusing: false

  function refocus() {
    root.refocusing = true
    refocusTimer.restart()
  }

  Timer {
    id: refocusTimer
    interval: 30
    onTriggered: root.refocusing = false
  }

  WlrLayershell.keyboardFocus: root.grabsKeyboard && root.isOpen && !root.refocusing
      ? WlrKeyboardFocus.Exclusive
      : WlrKeyboardFocus.None

  implicitWidth: root.panelX + root.drawerWidth + root.flareRadius * 2 + root.panelRightPad
  implicitHeight: Math.max(1, root.targetHeight + Theme.shadowSize)

  mask: Region { item: panel }

  onIsOpenChanged: {
    if (!root.isOpen)
      DrawerManager.popup?.close()
    if (root.isOpen)
      DrawerManager.current = root.name
    else if (DrawerManager.current === root.name)
      DrawerManager.current = ""
  }

  Connections {
    target: DrawerManager
    function onCurrentChanged() {
      root.isOpen = DrawerManager.current === root.name
    }
  }

  Connections {
    target: Hyprland
    function onFocusedWorkspaceChanged() { root.isOpen = false }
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
    visible: root.shown

    DrawerShape {
      anchors.fill: parent
      flareRadius: root.flareRadius
      radius: root.radius
      borderWidth: root.borderWidth
      layer.enabled: true
      layer.effect: Shadow {}
    }

    MouseArea {
      anchors.fill: parent
      onPressed: DrawerManager.popup?.close()
    }

    FocusScope {
      id: contentContainer
      focus: root.isOpen
      Keys.onPressed: event => {
        const modifiers = [Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_AltGr,
                           Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_CapsLock]
        if (modifiers.includes(event.key))
          return
        if (event.key === Qt.Key_Escape && DrawerManager.popup) {
          if (DrawerManager.popup.closeInnermost)
            DrawerManager.popup.closeInnermost()
          else
            DrawerManager.popup.close()
          event.accepted = true
          return
        }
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
