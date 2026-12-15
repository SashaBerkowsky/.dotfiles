import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.themes

PanelWindow {
  id: root
  required property ShellScreen modelData
  property string name: "drawer"
  property int drawerWidth: 320
  property int verticalPadding: 24
  property int horizontalPadding: 24
  property int borderWidth: 1
  property int flareRadius: Theme.radius
  property int radius: Theme.radius
  property bool grabsKeyboard: true

  readonly property bool isOpen: DrawerManager.current === root.name
      && (DrawerManager.screen === "" || DrawerManager.screen === root.modelData.name)
  readonly property bool shown: root.isOpen || root.progress > 0

  signal drawerOpened()
  signal drawerClosed()

  readonly property int targetHeight: contentContainer.childrenRect.height + root.verticalPadding
  property int closedHeight: root.targetHeight

  readonly property bool edgeLeft: root.anchors.left && !root.anchors.right
  readonly property bool edgeRight: root.anchors.right && !root.anchors.left
  readonly property int edgeInset: Theme.gapsOut - root.flareRadius
  readonly property int panelX: root.edgeLeft ? root.edgeInset : Theme.shadowSize
  readonly property int panelRightPad: root.edgeRight ? root.edgeInset : Theme.shadowSize

  property real progress: root.isOpen ? 1 : 0
  Behavior on progress {
    NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic }
  }

  onIsOpenChanged: if (root.isOpen) root.drawerOpened()
  onShownChanged: {
    if (root.shown) return
    root.closedHeight = root.targetHeight
    Qt.callLater(() => root.drawerClosed())
  }

  screen: root.modelData
  visible: true
  color: "transparent"
  exclusiveZone: 0
  WlrLayershell.namespace: "qs-drawer-" + root.name
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: !root.grabsKeyboard || !root.isOpen ? WlrKeyboardFocus.None
      : DrawerManager.popup && !DrawerManager.popup.keepsFocus ? WlrKeyboardFocus.OnDemand
      : WlrKeyboardFocus.Exclusive

  implicitWidth: root.panelX + root.drawerWidth + root.flareRadius * 2 + root.panelRightPad
  implicitHeight: Math.max(1, (root.shown ? root.targetHeight : root.closedHeight) + Theme.shadowSize)

  mask: Region { item: panel }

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
        const popup = DrawerManager.popup
        if (event.key === Qt.Key_Escape && popup) {
          if (popup.closeInnermost) popup.closeInnermost()
          else popup.close()
        } else {
          DrawerManager.close(root.name)
        }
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
