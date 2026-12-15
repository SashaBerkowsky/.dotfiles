import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

Item {
  id: root
  property int selectedIdx: 0
  readonly property int rowCount: 3
  readonly property real step: 0.05

  // Fixed height that already leaves room for one device select, so revealing
  // it animates inside the island instead of resizing the drawer every frame.
  // The trailing 6 is the highlight's overhang below the last row, so whatever
  // sits under the island keeps its gap.
  implicitHeight: player.height + column.spacing * 2 + outputRow.restHeight + inputRow.restHeight
      + 8 + 28 + 6
  focus: true

  // Device list of the selected slider row (1 = output, 2 = input).
  property bool deviceOpen: false
  property int deviceIdx: 0
  readonly property Item select: root.selectedIdx === 1 ? outputSelect : root.selectedIdx === 2 ? inputSelect : null

  onSelectedIdxChanged: root.deviceOpen = false

  function reset() {
    root.selectedIdx = 0
    root.deviceOpen = false
  }

  function toggleDevices() {
    if (!root.select) return
    root.deviceIdx = Math.max(0, root.select.devices.indexOf(root.select.current))
    root.deviceOpen = !root.deviceOpen
  }

  function pickDevice(node) {
    Audio.setDevice(node)
    root.deviceOpen = false
  }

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
    if (root.deviceOpen && root.select) {
      const n = root.select.devices.length
      if (k === Qt.Key_J || k === Qt.Key_Down)
        root.deviceIdx = (root.deviceIdx + 1) % n
      else if (k === Qt.Key_K || k === Qt.Key_Up)
        root.deviceIdx = (root.deviceIdx - 1 + n) % n
      else if (shift && (k === Qt.Key_Return || k === Qt.Key_Enter))
        root.deviceOpen = false
      else if (k === Qt.Key_Return || k === Qt.Key_Enter)
        root.pickDevice(root.select.devices[root.deviceIdx])
      else if (k === Qt.Key_Escape || k === Qt.Key_Space)
        root.deviceOpen = false
      else
        return
      event.accepted = true
      return
    }
    if (root.select && (k === Qt.Key_Space || (shift && (k === Qt.Key_Return || k === Qt.Key_Enter))))
      root.toggleDevices()
    else if (shift && root.select && (k === Qt.Key_H || k === Qt.Key_L))
      Audio.cycleDevice(root.selectedIdx === 1, k === Qt.Key_H ? -1 : 1)
    else if (shift && (k === Qt.Key_Return || k === Qt.Key_Enter)) {
      Audio.focusPlayer(Audio.player)
      DrawerManager.close()
    }
    else if (shift && k === Qt.Key_H)
      Audio.cyclePlayer(-1)
    else if (shift && k === Qt.Key_L)
      Audio.cyclePlayer(1)
    else if (k === Qt.Key_J || k === Qt.Key_Down)
      root.selectedIdx = (root.selectedIdx + 1) % root.rowCount
    else if (k === Qt.Key_K || k === Qt.Key_Up)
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
    // Final position and size of the selected row, so the highlight animates
    // in step with the device select instead of chasing it frame by frame.
    readonly property real targetY: root.selectedIdx === 0 ? 0
        : root.selectedIdx === 1 ? player.height + column.spacing
        : player.height + column.spacing + outputRow.restHeight + column.spacing
    readonly property real targetHeight: root.selectedIdx === 0 ? player.height
        : root.selectedIdx === 1 ? outputRow.fullHeight : inputRow.fullHeight
    x: -8
    width: root.width + 16
    y: highlight.targetY - 6
    height: highlight.targetHeight + 12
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
      id: player
      Layout.fillWidth: true
      HoverHandler { onHoveredChanged: if (hovered) root.selectedIdx = 0 }
    }

    ColumnLayout {
      id: outputRow
      readonly property bool expanded: root.selectedIdx === 1
      readonly property real restHeight: outputSlider.implicitHeight
      readonly property real fullHeight: restHeight + (expanded ? 8 + outputSelect.fullHeight : 0)
      Layout.fillWidth: true
      spacing: 0
      HoverHandler { onHoveredChanged: if (hovered) root.selectedIdx = 1 }

      VolumeSlider {
        id: outputSlider
        Layout.fillWidth: true
        node: Audio.sink
        selected: root.selectedIdx === 1
        icon: "volume_up"
        mutedIcon: "volume_off"
      }

      Item {
        Layout.fillWidth: true
        Layout.preferredHeight: outputRow.expanded ? 8 + outputSelect.fullHeight : 0
        clip: true
        opacity: outputRow.expanded ? 1 : 0
        Behavior on Layout.preferredHeight { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

        DeviceSelect {
          id: outputSelect
          y: 8
          width: parent.width
          output: true
          open: root.deviceOpen && outputRow.expanded
          index: root.deviceIdx
          onIndexChanged: root.deviceIdx = index
          onToggled: root.toggleDevices()
          onPicked: node => root.pickDevice(node)
        }
      }
    }

    ColumnLayout {
      id: inputRow
      readonly property bool expanded: root.selectedIdx === 2
      readonly property real restHeight: inputSlider.implicitHeight
      readonly property real fullHeight: restHeight + (expanded ? 8 + inputSelect.fullHeight : 0)
      Layout.fillWidth: true
      spacing: 0
      HoverHandler { onHoveredChanged: if (hovered) root.selectedIdx = 2 }

      VolumeSlider {
        id: inputSlider
        Layout.fillWidth: true
        node: Audio.source
        selected: root.selectedIdx === 2
        icon: "mic"
        mutedIcon: "mic_off"
      }

      Item {
        Layout.fillWidth: true
        Layout.preferredHeight: inputRow.expanded ? 8 + inputSelect.fullHeight : 0
        clip: true
        opacity: inputRow.expanded ? 1 : 0
        Behavior on Layout.preferredHeight { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

        DeviceSelect {
          id: inputSelect
          y: 8
          width: parent.width
          output: false
          open: root.deviceOpen && inputRow.expanded
          index: root.deviceIdx
          onIndexChanged: root.deviceIdx = index
          onToggled: root.toggleDevices()
          onPicked: node => root.pickDevice(node)
        }
      }
    }
  }
}
