import Quickshell
import QtQuick
import qs.components

Variants {
  model: Quickshell.screens

  Drawer {
    id: root
    name: DrawerManager.tooltip
    // Views switch by closing and reopening, so the width never changes while shown.
    drawerWidth: TooltipManager.view === "notifications" ? 360 : 300

    anchors {
      top: true
      right: true
    }

    onDrawerClosed: {
      network.reset()
      bluetooth.reset()
      notifications.reset()
      TooltipManager.reopen()
    }

    FocusScope {
      readonly property string view: TooltipManager.view === "bluetooth" || TooltipManager.view === "notifications"
          ? TooltipManager.view : "network"

      anchors.left: parent.left
      anchors.right: parent.right
      height: view === "bluetooth" ? bluetooth.implicitHeight
          : view === "notifications" ? notifications.implicitHeight
          : network.implicitHeight
      focus: true

      FocusScope {
        anchors.left: parent.left
        anchors.right: parent.right
        height: network.implicitHeight
        visible: parent.view === "network"
        focus: visible

        NetworkDrawerContent {
          id: network
          anchors.left: parent.left
          anchors.right: parent.right
          active: root.isOpen && parent.visible
        }
      }

      FocusScope {
        anchors.left: parent.left
        anchors.right: parent.right
        height: bluetooth.implicitHeight
        visible: parent.view === "bluetooth"
        focus: visible

        BluetoothDrawerContent {
          id: bluetooth
          anchors.left: parent.left
          anchors.right: parent.right
          active: root.isOpen && parent.visible
        }
      }

      FocusScope {
        anchors.left: parent.left
        anchors.right: parent.right
        height: notifications.implicitHeight
        visible: parent.view === "notifications"
        focus: visible

        NotificationsDrawerContent {
          id: notifications
          anchors.left: parent.left
          anchors.right: parent.right
          focus: true
          active: root.isOpen && parent.visible
        }
      }
    }
  }
}
