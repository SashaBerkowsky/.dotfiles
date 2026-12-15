import Quickshell
import Quickshell.Io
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
  // True while rows slide after the list changes; rows wait for it before
  // expanding, or the slide lands them on top of the expanded row.
  readonly property bool settling: settle.running

  Timer { id: settle; interval: Theme.animNormal + 40 }
  Connections {
    target: Clipboard
    function onEntriesChanged() { settle.restart() }
  }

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

        // Thumbnail only on the selected row; the row animates its height.
        Image {
          readonly property bool shown: row.isImage && row.ListView.isCurrentItem && !root.settling
          visible: row.isImage
          height: shown ? 56 : 0
          opacity: shown ? 1 : 0
          Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
          width: Math.min(parent.width, implicitWidth * height / Math.max(1, implicitHeight))
          fillMode: Image.PreserveAspectFit
          asynchronous: true
          cache: false
          sourceSize.height: 112
          source: row.isImage ? "file://" + Clipboard.dir + "/" + modelData.id : ""
        }

        // The first lines of a text entry, as copied, on the selected row.
        // Loaded on selection and kept afterwards so the collapse stays smooth.
        property string snippet: ""
        FileView {
          id: snippetFile
          path: !row.isImage && row.ListView.isCurrentItem ? Clipboard.dir + "/" + row.modelData.id : ""
          printErrors: false
          onLoaded: row.snippet = snippetFile.text().slice(0, 1000)
        }

        Text {
          readonly property string trimmed: row.snippet.trim()
          readonly property bool shown: !row.isImage && row.ListView.isCurrentItem && !root.settling
              && (trimmed.includes("\n") || trimmed.length > 48)
          x: 24
          width: parent.width - 24
          height: shown ? implicitHeight : 0
          clip: true
          opacity: shown ? 1 : 0
          Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
          text: row.snippet.replace(/\s+$/, "")
          textFormat: Text.PlainText
          wrapMode: Text.WrapAnywhere
          maximumLineCount: 4
          elide: Text.ElideRight
          color: Theme.fgMuted
          font.family: "JetBrainsMono Nerd Font"
          font.pixelSize: Theme.fontSizeSmall - 1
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
