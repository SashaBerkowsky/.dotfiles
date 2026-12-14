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

  readonly property int targetHeight: contentContainer.childrenRect.height + root.verticalPadding

  // 0 = closed, 1 = open. Only the panel inside slides; the window keeps a fixed
  // size, because resizing a layer surface every frame makes the animation stutter.
  property real progress: root.isOpen ? 1 : 0
  Behavior on progress {
    NumberAnimation {
      duration: 300
      easing.type: Easing.OutCubic
    }
  }

  // Unmapped when fully closed, so no empty surface is left on screen.
  visible: root.isOpen || root.progress > 0
  color: "transparent"
  exclusiveZone: 0
  // Matched by a no_anim layer rule in hyprland.lua so Hyprland's own layer
  // fade doesn't run on top of the slide below.
  WlrLayershell.namespace: "qs-drawer-" + root.name
  implicitWidth: root.drawerWidth
  implicitHeight: Math.max(1, root.targetHeight)

  // Clicks only hit the visible part of the panel, not the transparent rest.
  mask: Region { item: panel }

  IpcHandler {
    target: root.name

    function toggle(): void { root.isOpen = !root.isOpen }
    function open(): void { root.isOpen = true }
    function close(): void { root.isOpen = false }
  }

  Item {
    anchors.fill: parent
    clip: true

    Rectangle {
      id: panel
      width: parent.width
      height: root.targetHeight
      y: -(1 - root.progress) * root.targetHeight
      color: Theme.bg

      Item {
        id: contentContainer
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: root.verticalPadding / 2
        anchors.leftMargin: root.horizontalPadding
        anchors.rightMargin: root.horizontalPadding
      }
    }
  }

  default property alias content: contentContainer.data
}
