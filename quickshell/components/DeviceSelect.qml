import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

// Pick the default output or input device. Shows the current device; the
// device list opens in a popup under it, so the drawer never resizes.
Item {
  id: root
  property bool output: true
  property bool open: false
  property int index: 0
  readonly property var devices: Audio.devicesFor(root.output)
  readonly property var current: root.output ? Audio.sink : Audio.source
  readonly property real fullHeight: 28

  // The list only shows while this select is on screen and its drawer has
  // finished sliding in, so the popup is placed against the final position.
  readonly property bool listShown: root.open && root.visible
      && (root.QsWindow.window?.isOpen ?? false) && (root.QsWindow.window?.progress ?? 0) >= 1

  signal toggled()
  signal picked(var node)

  implicitHeight: root.fullHeight

  Rectangle {
    id: box
    anchors.fill: parent
    radius: Theme.rowRadius
    color: Theme.bg

    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: 10
      anchors.rightMargin: 6
      spacing: 6

      Text {
        Layout.fillWidth: true
        text: Audio.deviceName(root.current)
        elide: Text.ElideRight
        color: Theme.fg
        font.family: Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall
      }

      Text {
        text: "expand_more"
        color: Theme.fgDim
        font.family: Theme.iconFontFamily
        font.pixelSize: 18
        rotation: root.listShown ? 180 : 0
        Behavior on rotation { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.toggled()
    }
  }

  PopupWindow {
    id: popup
    property real reveal: root.listShown ? 1 : 0
    Behavior on reveal { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

    visible: popup.reveal > 0
    onVisibleChanged: if (popup.visible) popup.anchor.updateAnchor()
    anchor.item: box
    anchor.rect.x: 0
    anchor.rect.y: box.height + 4
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.All
    color: "transparent"
    implicitWidth: box.width
    implicitHeight: list.implicitHeight + 8

    Rectangle {
      width: parent.width
      height: parent.height
      y: -6 * (1 - popup.reveal)
      opacity: popup.reveal
      radius: Theme.rowRadius
      color: Theme.bg
      border.width: 1
      border.color: Theme.border

      Column {
        id: list
        anchors.fill: parent
        anchors.margins: 4

        Repeater {
          model: root.devices

          delegate: Rectangle {
            id: item
            required property var modelData
            required property int index
            readonly property bool isCurrent: item.modelData === root.current

            width: list.width
            height: 26
            radius: Theme.rowRadius - 2
            color: item.index === root.index ? Theme.selection : "transparent"

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 6
              anchors.rightMargin: 6
              spacing: 6

              Text {
                Layout.fillWidth: true
                text: Audio.deviceName(item.modelData)
                elide: Text.ElideRight
                color: item.isCurrent ? Theme.fg : Theme.fgMuted
                font.family: Theme.fontFamily
                font.weight: Theme.fontWeight
                font.pixelSize: Theme.fontSizeSmall
              }

              Text {
                visible: item.isCurrent
                text: "check"
                color: Theme.blue
                font.family: Theme.iconFontFamily
                font.pixelSize: 16
              }
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onEntered: root.index = item.index
              onClicked: root.picked(item.modelData)
            }
          }
        }
      }
    }
  }
}
