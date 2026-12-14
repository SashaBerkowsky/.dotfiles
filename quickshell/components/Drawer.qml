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

  readonly property int targetHeight: contentContainer.childrenRect.height + root.verticalPadding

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

  implicitWidth: root.drawerWidth + root.flareRadius * 2 + Theme.shadowSize * 2
  implicitHeight: Math.max(1, root.targetHeight + Theme.shadowSize)

  mask: Region { item: panel }

  IpcHandler {
    target: root.name

    function toggle(): void { root.isOpen = !root.isOpen }
    function open(): void { root.isOpen = true }
    function close(): void { root.isOpen = false }
  }

  Item {
    id: panel
    x: Theme.shadowSize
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

    Item {
      id: contentContainer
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
