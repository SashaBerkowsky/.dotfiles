pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import QtQuick

Singleton {
  id: root

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource

  readonly property var players: Mpris.players.values
  readonly property var player: players.find(p => p.isPlaying) ?? players[0] ?? null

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
