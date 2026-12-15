import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.services
import qs.themes

ColumnLayout {
  id: root
  readonly property var adapter: Connectivity.adapter

  spacing: 8
  property bool active: false

  onActiveChanged: {
    if (root.active) {
      scanDelay.restart()
      return
    }
    scanDelay.stop()
    if (root.adapter?.discovering) root.adapter.discovering = false
  }

  function reset() {
    list.currentIndex = 0
  }

  Timer {
    id: scanDelay
    interval: 300
    onTriggered: if (root.adapter?.enabled) root.adapter.discovering = true
  }

  function activate(device) {
    if (device.connected)
      device.disconnect()
    else if (device.paired)
      device.connect()
    else {
      device.trusted = true
      device.pair()
    }
  }

  function status(device) {
    if (device.pairing) return "Pairing…"
    if (device.state === BluetoothDeviceState.Connecting) return "Connecting…"
    if (device.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…"
    if (device.connected && device.batteryAvailable)
      return Math.round(device.battery > 1 ? device.battery : device.battery * 100) + "%"
    if (device.connected) return "Connected"
    if (device.paired) return "Paired"
    return ""
  }

  DrawerHeader {
    Layout.fillWidth: true
    title: "Bluetooth"
    checked: Connectivity.bluetoothEnabled
    onToggled: {
      if (!root.adapter) return
      root.adapter.enabled = !root.adapter.enabled
      if (root.adapter.enabled) root.adapter.discovering = true
    }
  }


  DrawerList {
    id: list
    Layout.fillWidth: true
    placeholder: !root.adapter ? "No adapter" : "Bluetooth is off"
    loading: Connectivity.bluetoothEnabled && root.active
    items: Connectivity.bluetoothDevices
    onActivated: device => root.activate(device)

    delegate: DrawerListRow {
      required property var modelData
      icon: Connectivity.deviceIcon(modelData.icon)
      iconFilled: modelData.connected
      text: modelData.name
      status: root.status(modelData)
      trailingIcon: modelData.connected && modelData.batteryAvailable ? "battery_full" : ""
      onClicked: root.activate(modelData)
    }
  }
}
