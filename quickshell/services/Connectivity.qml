pragma Singleton

import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property var devices: Networking.devices.values
  readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired) ?? null
  readonly property bool wiredConnected: wiredDevice?.connected ?? false
  readonly property bool wifiEnabled: Networking.wifiEnabled

  readonly property var wifiNetworks: {
    if (!wifiDevice || !wifiEnabled) return []
    return wifiDevice.networks.values
      .filter(n => n.name)
      .sort((a, b) => (b.connected - a.connected)
        || (b.known - a.known)
        || (root.signalLevel(b.signalStrength) - root.signalLevel(a.signalStrength))
        || a.name.localeCompare(b.name))
  }
  readonly property var activeWifi: wifiNetworks.find(n => n.connected) ?? null

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool bluetoothEnabled: adapter?.enabled ?? false
  readonly property var bluetoothDevices: {
    if (!adapter || !bluetoothEnabled) return []
    return adapter.devices.values
      .filter(d => d.name && d.name !== d.address.replace(/:/g, "-"))
      .sort((a, b) => (b.connected - a.connected)
        || (b.paired - a.paired)
        || a.name.localeCompare(b.name))
  }
  readonly property bool bluetoothConnected: bluetoothDevices.some(d => d.connected)

  readonly property string networkIcon: wiredConnected ? "lan"
    : !wifiEnabled ? "wifi_off"
    : activeWifi ? wifiIcon(activeWifi.signalStrength)
    : "signal_wifi_bad"

  readonly property string bluetoothIcon: !bluetoothEnabled ? "bluetooth_disabled"
    : bluetoothConnected ? "bluetooth_connected"
    : "bluetooth"

  function signalLevel(strength) {
    const s = strength > 1 ? strength / 100 : strength
    return s > 0.8 ? 4 : s > 0.55 ? 3 : s > 0.3 ? 2 : s > 0.1 ? 1 : 0
  }

  function wifiIcon(strength) {
    return ["signal_wifi_0_bar", "network_wifi_1_bar", "network_wifi_2_bar",
            "network_wifi_3_bar", "signal_wifi_4_bar"][signalLevel(strength)]
  }

  function deviceIcon(icon) {
    const map = {
      "audio-headset": "headset_mic",
      "audio-headphones": "headphones",
      "audio-card": "speaker",
      "audio-speakers": "speaker",
      "input-mouse": "mouse",
      "input-keyboard": "keyboard",
      "input-gaming": "sports_esports",
      "input-tablet": "stylus",
      "phone": "mobile",
      "computer": "computer",
      "video-display": "tv",
      "printer": "print",
    }
    return map[icon] ?? "bluetooth"
  }

  function toggleWifi() {
    Networking.wifiEnabled = !Networking.wifiEnabled
  }

  function toggleBluetooth() {
    if (!root.adapter) return
    root.adapter.enabled = !root.adapter.enabled
  }

  IpcHandler {
    target: "connectivity"
    function toggleWifi(): void { root.toggleWifi() }
    function toggleBluetooth(): void { root.toggleBluetooth() }
  }

  function isSecured(network) {
    return network.security !== undefined
      && network.security !== WifiSecurityType.Open
      && network.security !== WifiSecurityType.Owe
  }
}
