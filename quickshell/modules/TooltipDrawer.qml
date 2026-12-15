import Quickshell
import QtQuick
import qs.components

Scope {
  Drawer {
    id: root
    name: TooltipManager.drawer
    drawerWidth: 300

    anchors {
      top: true
      right: true
    }

    onProgressChanged: if (!root.isOpen && root.progress < 0.02) Qt.callLater(TooltipManager.reopen)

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
