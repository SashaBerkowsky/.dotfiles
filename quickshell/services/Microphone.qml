pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Apps recording from a microphone, and the default mic's mute switch.
Singleton {
  id: root

  readonly property var inputStreams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioInStream)

  // streams recording a speaker's monitor (visualizers, screen recorders' system audio)
  // and pavucontrol's level meters aren't the mic being used
  function isMic(node) {
    const props = node.properties
    return props["stream.capture.sink"] !== "true"
        && props["stream.monitor"] !== "true"
        && props["media.name"] !== "Peak detect"
  }

  readonly property var streams: root.inputStreams.filter(n => root.isMic(n))
  readonly property bool active: root.streams.length > 0
  readonly property bool muted: Audio.source?.audio?.muted ?? false

  function toggleMute() {
    Audio.toggleMute(Audio.source)
  }

  PwObjectTracker {
    objects: root.inputStreams
  }
}
