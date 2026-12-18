import QtQuick
import Quickshell
import qs.themes

ListView {
  id: root
  property var items: []
  property int rowHeight: Theme.rowHeight
  property int maxRows: 6
  property string placeholder: ""
  property bool loading: false
  // Off to leave Tab / Shift+Tab to an enclosing DrawerTabs (j/k, arrows still move).
  property bool tabNavigation: true
  // Item property that identifies a row across updates, so changes animate as
  // insertions and removals instead of rebuilding the list.
  property string itemKey: ""
  property real shimmer: 0
  // Last pointer position (global) that selected a row by hovering.
  property point lastHover: Qt.point(-1, -1)
  readonly property var selectedItem: currentIndex >= 0 && currentIndex < items.length ? items[currentIndex] : null
  signal activated(var item)
  // Backspace / Delete on the selected row; with Shift, on every row.
  signal removeRequested(var item)
  signal clearRequested()
  // Shift+Enter on the selected row, when `previewable` (otherwise it activates).
  property bool previewable: false
  signal previewRequested(var item)

  model: ScriptModel { values: root.items; objectProp: root.itemKey }
  implicitHeight: root.maxRows * root.rowHeight
  clip: true
  focus: true
  boundsBehavior: Flickable.StopAtBounds
  keyNavigationEnabled: false

  highlight: Rectangle { color: Theme.selection; radius: Theme.rowRadius }
  highlightMoveDuration: Theme.animFast
  highlightResizeDuration: Theme.animFast

  Text {
    parent: root
    x: 8
    height: root.rowHeight
    verticalAlignment: Text.AlignVCenter
    visible: root.count === 0 && !root.loading && root.placeholder !== ""
    text: root.placeholder
    color: Theme.fgDim
    font.family: Theme.fontFamily
    font.weight: Theme.fontWeight
    font.pixelSize: Theme.fontSize
  }

  NumberAnimation on shimmer {
    running: root.loading && root.visible
    from: 0
    to: 1
    duration: 1400
    loops: Animation.Infinite
  }

  Column {
    parent: root
    y: root.contentHeight - root.contentY
    width: root.width
    opacity: root.loading ? 1 : 0

    Behavior on opacity { NumberAnimation { duration: 200 } }

    Repeater {
      model: Math.max(0, root.maxRows - root.count)

      delegate: Item {
        required property int index
        readonly property real pulse: 0.5 + 0.5 * Math.sin((root.shimmer - index * 0.12) * Math.PI * 2)

        width: root.width
        height: root.rowHeight
        opacity: 0.25 + 0.35 * pulse

        Rectangle {
          id: skeletonIcon
          x: 8
          anchors.verticalCenter: parent.verticalCenter
          width: 16
          height: 16
          radius: 8
          color: Theme.bgHighlight
        }

        Rectangle {
          anchors.left: skeletonIcon.right
          anchors.leftMargin: 8
          anchors.verticalCenter: parent.verticalCenter
          width: (parent.width - 48) * [0.62, 0.45, 0.7, 0.38, 0.55, 0.48][(root.count + index) % 6]
          height: 10
          radius: 5
          color: Theme.bgHighlight
        }
      }
    }
  }

  function move(step) {
    if (root.count > 0)
      root.currentIndex = (root.currentIndex + step + root.count) % root.count
  }

  Keys.onPressed: event => {
    if ((event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) && (event.modifiers & Qt.ShiftModifier)) {
      if (root.count > 0) root.clearRequested()
    } else if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
      if (root.selectedItem) root.removeRequested(root.selectedItem)
    } else if ((root.tabNavigation && event.key === Qt.Key_Tab) || event.key === Qt.Key_J || event.key === Qt.Key_Down) {
      root.move(1)
    } else if ((root.tabNavigation && event.key === Qt.Key_Backtab) || event.key === Qt.Key_K || event.key === Qt.Key_Up) {
      root.move(-1)
    } else if (root.previewable && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
               && (event.modifiers & Qt.ShiftModifier)) {
      if (root.selectedItem) root.previewRequested(root.selectedItem)
    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
      if (root.selectedItem) root.activated(root.selectedItem)
    } else {
      return
    }
    event.accepted = true
  }
}
