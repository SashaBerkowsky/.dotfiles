import Quickshell
import QtQuick
import qs.components

Variants {
  model: Quickshell.screens

  Drawer {
    id: root
    name: DrawerManager.tooltip
    drawerWidth: 300

    anchors {
      top: true
      right: true
    }

    onDrawerClosed: {
      network.reset()
      bluetooth.reset()
      TooltipManager.reopen()
    }

    FocusScope {
      readonly property bool showBluetooth: TooltipManager.view === "bluetooth"

      anchors.left: parent.left
      anchors.right: parent.right
      height: showBluetooth ? bluetooth.implicitHeight : network.implicitHeight
      focus: true

      FocusScope {
        anchors.left: parent.left
        anchors.right: parent.right
        height: network.implicitHeight
        visible: !parent.showBluetooth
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
        visible: parent.showBluetooth
        focus: visible

        BluetoothDrawerContent {
          id: bluetooth
          anchors.left: parent.left
          anchors.right: parent.right
          active: root.isOpen && parent.visible
        }
      }
    }
  }
}
