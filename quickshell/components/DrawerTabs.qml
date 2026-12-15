import QtQuick
import QtQuick.Layouts
import qs.themes

// Titled tabs for a drawer column. Tab / Shift+Tab or a click on a title switch
// pages. Pages are stacked, so the column keeps the height of the tallest one.
FocusScope {
  id: root
  property list<string> titles
  // Optional text after each title, e.g. a count (same order as titles).
  property var suffixes: []
  property int currentIndex: 0
  property int spacing: 12
  default property alias pages: stack.data
  // Space above the pages (titles + gap), to size a page against a neighbour.
  readonly property int pageTop: header.height + root.spacing

  implicitHeight: header.height + root.spacing + stack.implicitHeight

  function select(index) {
    const n = root.titles.length
    const next = (index % n + n) % n
    if (next === root.currentIndex) return
    slideIn.dir = next > root.currentIndex ? 1 : -1
    root.currentIndex = next
    slideIn.restart()
  }

  function reset() {
    root.currentIndex = 0
  }

  Keys.onPressed: event => {
    if (event.key === Qt.Key_Tab)
      root.select(root.currentIndex + 1)
    else if (event.key === Qt.Key_Backtab)
      root.select(root.currentIndex - 1)
    else
      return
    event.accepted = true
  }

  Item {
    id: header
    anchors.left: parent.left
    anchors.right: parent.right
    height: 28

    Row {
      id: labels
      anchors.verticalCenter: parent.verticalCenter
      spacing: 18

      Repeater {
        id: tabs
        model: root.titles

        delegate: SectionTitle {
          required property string modelData
          required property int index
          text: modelData + (root.suffixes[index] ?? "")
          color: index === root.currentIndex ? Theme.fg : Theme.fgDim
          Behavior on color { ColorAnimation { duration: Theme.animNormal } }

          MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: root.select(parent.index)
          }
        }
      }
    }

    Rectangle {
      readonly property Item target: tabs.count > 0 ? tabs.itemAt(root.currentIndex) : null
      anchors.bottom: parent.bottom
      x: labels.x + (target?.x ?? 0)
      width: target?.width ?? 0
      height: 2
      radius: 1
      color: Theme.blue

      Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
      Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    }
  }

  StackLayout {
    id: stack
    anchors.top: header.bottom
    anchors.topMargin: root.spacing
    anchors.left: parent.left
    anchors.right: parent.right
    height: stack.implicitHeight
    currentIndex: root.currentIndex
    transform: Translate { id: slide }
  }

  ParallelAnimation {
    id: slideIn
    property int dir: 1
    NumberAnimation { target: slide; property: "x"; from: 16 * slideIn.dir; to: 0; duration: Theme.animNormal; easing.type: Easing.OutCubic }
    NumberAnimation { target: stack; property: "opacity"; from: 0; to: 1; duration: Theme.animNormal; easing.type: Easing.OutCubic }
  }
}
