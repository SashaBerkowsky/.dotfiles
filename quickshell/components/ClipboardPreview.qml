import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

// Floating detail view of one clipboard entry, centred under the drawer: the
// whole text (scrollable), or the image at a readable size. A layer surface of
// its own rather than a popup, so overlays such as screenshot tools stack above
// it, and it never takes keyboard focus from the drawer.
PanelWindow {
  id: root
  property var drawer: null
  property var entry: null
  // Position of the entry in its list, so a change slides in from that side.
  property int index: 0
  property bool open: false
  signal closeRequested()

  readonly property bool isImage: root.entry?.type === "image"
  readonly property int cardWidth: 480
  readonly property int maxBodyHeight: 360
  readonly property int maxChars: 20000
  readonly property bool shown: root.open && root.entry !== null
      && (root.drawer?.isOpen ?? false) && (root.drawer?.progress ?? 0) >= 1
  // The drawer keeps exclusive keyboard focus while this is its popup.
  readonly property bool keepsFocus: true
  property string fullText: ""

  // Called by the drawer on Escape and by clicks outside.
  function close() { root.closeRequested() }

  onShownChanged: {
    if (root.shown) {
      if (DrawerManager.popup && DrawerManager.popup !== root) DrawerManager.popup.close()
      DrawerManager.popup = root
    } else if (DrawerManager.popup === root) {
      DrawerManager.popup = null
    }
  }

  property real reveal: root.shown ? 1 : 0
  Behavior on reveal { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

  // Slide the new content in from the side the selection moved towards.
  property var shownId: null
  property int lastIndex: 0
  onEntryChanged: {
    const id = root.entry?.id ?? null
    if (id === root.shownId) return
    if (root.shownId !== null && root.reveal > 0) {
      swap.dir = root.index >= root.lastIndex ? 1 : -1
      swap.restart()
    }
    root.shownId = id
    root.lastIndex = root.index
  }

  screen: root.drawer?.screen ?? null
  visible: root.reveal > 0
  color: "transparent"
  exclusiveZone: 0
  WlrLayershell.namespace: "qs-clipboard-preview"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  anchors.top: true
  margins.top: (root.drawer?.targetHeight ?? 0) + 8
  // Sized for the largest card so the surface never resizes; only the card
  // inside animates, and the mask lets clicks around it through.
  implicitWidth: root.cardWidth + Theme.shadowSize * 2
  implicitHeight: root.maxBodyHeight + 140
  mask: Region { item: card }

  FileView {
    id: textFile
    path: root.entry && !root.isImage ? Clipboard.dir + "/" + root.entry.id : ""
    printErrors: false
    onPathChanged: root.fullText = ""
    onLoaded: root.fullText = textFile.text()
  }

  Rectangle {
    id: card
    x: Theme.shadowSize
    width: root.cardWidth
    height: column.implicitHeight + 24
    y: -6 * (1 - root.reveal)
    opacity: root.reveal
    radius: Theme.radius
    color: Theme.bg
    border.width: 1
    border.color: Theme.border
    clip: true

    Behavior on height { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }

    ColumnLayout {
      id: column
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: 12
      spacing: 10
      transform: Translate { id: shift }

      RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
          text: root.isImage ? "image" : "content_paste"
          color: Theme.fg
          font.family: Theme.iconFontFamily
          font.pixelSize: 18
        }

        Text {
          text: root.isImage ? "Image" : "Text"
          color: Theme.fg
          font.family: Theme.fontFamily
          font.weight: Font.Bold
          font.pixelSize: Theme.fontSize
        }

        Item { Layout.fillWidth: true }

        Text {
          readonly property var details: !root.entry ? []
              : root.isImage ? [root.entry.preview,
                                image.status === Image.Ready ? image.sourceSize.width + "×" + image.sourceSize.height : "",
                                Clipboard.size(root.entry.size)]
              : [root.fullText.split("\n").length + " lines", root.fullText.length + " chars",
                 Clipboard.size(root.entry.size)]
          text: details.filter(d => d !== "").concat(root.entry ? [Clipboard.age(root.entry.time)] : []).join(" · ")
          color: Theme.fgDim
          font.family: Theme.fontFamily
          font.weight: Theme.fontWeight
          font.pixelSize: Theme.fontSizeSmall
          font.features: { "tnum": 1 }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        implicitHeight: (root.isImage ? imageBox.height : flick.height) + 16
        radius: Theme.rowRadius
        color: Theme.bgDarker

        Flickable {
          id: flick
          visible: !root.isImage
          x: 8
          y: 8
          width: parent.width - 16
          height: Math.min(body.implicitHeight, root.maxBodyHeight)
          contentHeight: body.implicitHeight
          clip: true
          boundsBehavior: Flickable.StopAtBounds

          Text {
            id: body
            width: flick.width
            wrapMode: Text.WrapAnywhere
            textFormat: Text.PlainText
            text: root.fullText.length > root.maxChars
                ? root.fullText.slice(0, root.maxChars) + "\n… (" + (root.fullText.length - root.maxChars) + " more chars)"
                : root.fullText
            onTextChanged: flick.contentY = 0
            color: Theme.fg
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: Theme.fontSizeSmall
          }
        }

        Item {
          id: imageBox
          visible: root.isImage
          x: 8
          y: 8
          width: parent.width - 16
          readonly property real scale: image.status !== Image.Ready ? 1
              : Math.min(1, imageBox.width / image.sourceSize.width, root.maxBodyHeight / image.sourceSize.height)
          height: image.status === Image.Ready ? Math.round(image.sourceSize.height * imageBox.scale) : 120

          Image {
            id: image
            anchors.centerIn: parent
            // Natural size (sourceSize isn't set), so sizing never feeds back.
            width: Math.round(sourceSize.width * imageBox.scale)
            height: Math.round(sourceSize.height * imageBox.scale)
            asynchronous: true
            cache: false
            smooth: true
            mipmap: true
            source: root.entry && root.isImage ? "file://" + Clipboard.dir + "/" + root.entry.id : ""
          }
        }
      }

      Text {
        Layout.fillWidth: true
        text: "Enter copy · j/k next · Backspace remove · Esc close"
        color: Theme.fgDim
        font.family: Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall
        horizontalAlignment: Text.AlignHCenter
      }
    }

    ParallelAnimation {
      id: swap
      property int dir: 1
      NumberAnimation { target: shift; property: "y"; from: 10 * swap.dir; to: 0; duration: Theme.animNormal; easing.type: Easing.OutCubic }
      NumberAnimation { target: column; property: "opacity"; from: 0; to: 1; duration: Theme.animNormal; easing.type: Easing.OutCubic }
    }
  }
}
