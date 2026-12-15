import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

Item {
  id: root
  property int selectedIdx: 0
  readonly property int rowCount: 3
  readonly property real step: 0.05

  implicitHeight: column.implicitHeight
  focus: true

  function reset() { root.selectedIdx = 0 }

  function nodeAt(idx) {
    return idx === 1 ? Audio.sink : idx === 2 ? Audio.source : null
  }

  function adjust(direction) {
    if (root.selectedIdx === 0) {
      const p = Audio.player
      if (!p) return
      if (direction < 0 && p.canGoPrevious) p.previous()
      if (direction > 0 && p.canGoNext) p.next()
      return
    }
    const node = root.nodeAt(root.selectedIdx)
    Audio.setVolume(node, Audio.volume(node) + direction * root.step)
  }

  function activate() {
    if (root.selectedIdx === 0)
      Audio.player?.togglePlaying()
    else
      Audio.toggleMute(root.nodeAt(root.selectedIdx))
  }

  Keys.onPressed: event => {
    const k = event.key
    const shift = event.modifiers & Qt.ShiftModifier
    if (shift && (k === Qt.Key_Return || k === Qt.Key_Enter)) {
      Audio.focusPlayer(Audio.player)
      DrawerManager.close()
    }
    else if (shift && k === Qt.Key_H)
      Audio.cyclePlayer(-1)
    else if (shift && k === Qt.Key_L)
      Audio.cyclePlayer(1)
    else if (k === Qt.Key_Tab || k === Qt.Key_J || k === Qt.Key_Down)
      root.selectedIdx = (root.selectedIdx + 1) % root.rowCount
    else if (k === Qt.Key_Backtab || k === Qt.Key_K || k === Qt.Key_Up)
      root.selectedIdx = (root.selectedIdx - 1 + root.rowCount) % root.rowCount
    else if (k === Qt.Key_H || k === Qt.Key_Left || k === Qt.Key_Minus)
      root.adjust(-1)
    else if (k === Qt.Key_L || k === Qt.Key_Right || k === Qt.Key_Plus || k === Qt.Key_Equal)
      root.adjust(1)
    else if (k === Qt.Key_Return || k === Qt.Key_Enter)
      root.activate()
    else
      return
    event.accepted = true
  }

  Rectangle {
    id: highlight
    readonly property Item target: column.children[root.selectedIdx] ?? null
    x: -8
    width: root.width + 16
    y: (target?.y ?? 0) - 6
    height: (target?.height ?? 0) + 12
    radius: 8
    color: Theme.selection

    Behavior on y { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
    Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
  }

  ColumnLayout {
    id: column
    anchors.left: parent.left
    anchors.right: parent.right
    spacing: 16

    MediaPlayer {
      Layout.fillWidth: true
      HoverHandler { onHoveredChanged: if (hovered) root.selectedIdx = 0 }
    }

    VolumeSlider {
      Layout.fillWidth: true
      node: Audio.sink
      selected: root.selectedIdx === 1
      icon: "volume_up"
      mutedIcon: "volume_off"
      HoverHandler { onHoveredChanged: if (hovered) root.selectedIdx = 1 }
    }

    VolumeSlider {
      Layout.fillWidth: true
      node: Audio.source
      selected: root.selectedIdx === 2
      icon: "mic"
      mutedIcon: "mic_off"
      HoverHandler { onHoveredChanged: if (hovered) root.selectedIdx = 2 }
    }
  }
}
