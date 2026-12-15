import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

// Clipboard history: j/k (or arrows) to move, Enter or a click to copy,
// Backspace / Delete to forget an entry, Shift+Backspace to forget them all,
// Shift+Enter for a floating preview of the selected entry. Tab is left to the
// drawer's tabs.
FocusScope {
  id: root
  // Height to fill; the list grows to fit it (0 keeps its default rows).
  property int targetHeight: 0
  implicitHeight: root.targetHeight > 0 ? root.targetHeight : column.implicitHeight
  readonly property int count: list.count
  property bool previewOpen: false

  onVisibleChanged: if (!root.visible) root.previewOpen = false

  function reset() {
    root.previewOpen = false
    list.currentIndex = 0
    list.positionViewAtBeginning()
  }

  function copy(entry) {
    Clipboard.copy(entry)
    DrawerManager.close()
  }

  ColumnLayout {
    id: column
    anchors.left: parent.left
    anchors.right: parent.right
    spacing: 6

    DrawerList {
      id: list
      Layout.fillWidth: true
      Layout.preferredHeight: root.targetHeight > 0
          ? root.targetHeight - (footer.visible ? footer.implicitHeight + column.spacing : 0)
          : implicitHeight
      onCountChanged: if (list.count === 0) root.previewOpen = false
      focus: true
      tabNavigation: false
      items: Clipboard.entries
      itemKey: "id"
      placeholder: "Nothing copied yet"
      onActivated: item => root.copy(item)
      onRemoveRequested: item => Clipboard.remove(item)
      onClearRequested: Clipboard.clear()
      previewable: true
      onPreviewRequested: root.previewOpen = !root.previewOpen

      add: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animNormal; easing.type: Easing.OutCubic }
      }
      remove: Transition {
        ParallelAnimation {
          NumberAnimation { property: "opacity"; to: 0; duration: Theme.animNormal; easing.type: Easing.OutCubic }
          NumberAnimation { property: "x"; to: 24; duration: Theme.animNormal; easing.type: Easing.OutCubic }
        }
      }
      // Also settles rows caught mid add/remove, so none are left faded.
      displaced: Transition {
        NumberAnimation { properties: "x,y"; duration: Theme.animNormal; easing.type: Easing.OutCubic }
        NumberAnimation { property: "opacity"; to: 1; duration: Theme.animNormal }
      }

      delegate: DrawerListRow {
        id: row
        required property var modelData
        readonly property bool isImage: modelData.type === "image"
        icon: row.isImage ? "image" : "content_paste"
        text: row.isImage ? "Image · " + modelData.preview : modelData.preview
        status: (row.isImage ? Clipboard.size(modelData.size) + " · " : "") + Clipboard.age(modelData.time)
        onClicked: root.copy(modelData)

        Image {
          visible: row.isImage
          height: row.isImage ? 56 : 0
          width: Math.min(parent.width, implicitWidth * height / Math.max(1, implicitHeight))
          fillMode: Image.PreserveAspectFit
          asynchronous: true
          cache: false
          sourceSize.height: 112
          source: row.isImage ? "file://" + Clipboard.dir + "/" + modelData.id : ""
        }
      }
    }

    RowLayout {
      id: footer
      Layout.fillWidth: true
      Layout.leftMargin: 8
      Layout.rightMargin: 8
      visible: list.count > 0

      Item { Layout.fillWidth: true }

      Text {
        text: "Clear all"
        color: clearHover.hovered ? Theme.red : Theme.fgDim
        font.family: Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall
        Behavior on color { ColorAnimation { duration: 120 } }

        HoverHandler { id: clearHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: Clipboard.clear() }
      }
    }
  }

  ClipboardPreview {
    drawer: root.QsWindow.window
    entry: list.selectedItem
    index: list.currentIndex
    open: root.previewOpen
    onCloseRequested: root.previewOpen = false
  }
}
