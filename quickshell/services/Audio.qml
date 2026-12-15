pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import QtQuick
import QtQml

Singleton {
  id: root

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource

  readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && n.isSink)
  readonly property var sources: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && !n.isSink)

  function devicesFor(output) {
    return output ? root.sinks : root.sources
  }

  function deviceName(node) {
    return node?.description || node?.nickname || node?.name || "No device"
  }

  function setDevice(node) {
    if (!node) return
    if (node.isSink) Pipewire.preferredDefaultAudioSink = node
    else Pipewire.preferredDefaultAudioSource = node
  }

  function cycleDevice(output, step) {
    const list = root.devicesFor(output)
    if (list.length < 2) return
    const i = list.indexOf(output ? root.sink : root.source)
    root.setDevice(list[((i + step) % list.length + list.length) % list.length])
  }

  readonly property var players: Mpris.players.values
  property var activity: ({})

  readonly property var player: {
    let best = null
    let bestScore = -1
    for (const p of players) {
      const score = (root.activity[p.dbusName] ?? 0) * 2 + (p.isPlaying ? 1 : 0)
      if (score > bestScore) {
        best = p
        bestScore = score
      }
    }
    return best
  }

  function findWindow(player) {
    const keys = [player.desktopEntry, player.identity]
      .filter(k => k)
      .map(k => k.toLowerCase())
    const windows = Hyprland.toplevels.values.filter(window => {
      const classes = [window.wayland?.appId, window.lastIpcObject?.class, window.lastIpcObject?.initialClass]
        .filter(c => c)
        .map(c => c.toLowerCase())
      return classes.some(c => keys.some(k => c === k || (c.length >= 3 && (k.includes(c) || c.includes(k)))))
    })
    const title = player.trackTitle
    return windows.find(w => title && w.title.includes(title)) ?? windows[0] ?? null
  }

  function focusPlayer(player) {
    if (!player) return
    const window = root.findWindow(player)
    if (window) {
      const address = window.address.startsWith("0x") ? window.address : "0x" + window.address
      Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address}" })`)
    } else if (player.canRaise) {
      player.raise()
    } else if (player.desktopEntry) {
      Quickshell.execDetached(["gtk-launch", player.desktopEntry])
    }
  }

  function cyclePlayer(step) {
    if (root.players.length < 2) return
    const i = Math.max(0, root.players.indexOf(root.player))
    root.touch(root.players[(i + step + root.players.length) % root.players.length])
  }

  function touch(player) {
    const next = Object.assign({}, root.activity)
    next[player.dbusName] = Date.now()
    root.activity = next
  }

  Instantiator {
    model: Mpris.players

    delegate: Connections {
      required property var modelData
      target: modelData
      ignoreUnknownSignals: true

      function onPlaybackStateChanged() { root.touch(modelData) }
      function onTrackTitleChanged() { root.touch(modelData) }
    }
  }

  PwObjectTracker {
    objects: [root.sink, root.source].filter(n => n)
  }

  function volume(node) {
    return node?.audio?.volume ?? 0
  }

  function setVolume(node, value) {
    if (!node?.audio) return
    node.audio.muted = false
    node.audio.volume = Math.max(0, Math.min(1, value))
  }

  function toggleMute(node) {
    if (node?.audio) node.audio.muted = !node.audio.muted
  }
}
