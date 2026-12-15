import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.themes

PanelWindow {
  id: root
  property bool failed: false
  property string message: ""
  property bool open: false
  property bool copied: false

  property real progress: root.open ? 1 : 0
  Behavior on progress { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

  visible: root.open || root.progress > 0
  color: "transparent"
  exclusiveZone: 0
  WlrLayershell.namespace: "qs-reload-popup"
  WlrLayershell.layer: WlrLayer.Overlay

  anchors {
    top: true
    right: true
  }
  margins {
    top: Theme.gapsOut - Theme.shadowSize
    right: Theme.gapsOut - Theme.shadowSize
  }

  implicitWidth: card.width + Theme.shadowSize * 2
  implicitHeight: card.height + Theme.shadowSize * 2
  mask: Region { item: card }

  function show(failed, message) {
    root.failed = failed
    root.message = message
    root.open = true
    hideTimer.interval = failed ? 10000 : 2500
    hideTimer.restart()
  }

  Connections {
    target: Quickshell

    function onReloadCompleted() {
      Quickshell.inhibitReloadPopup()
      root.show(false, "")
    }

    function onReloadFailed(errorString) {
      Quickshell.inhibitReloadPopup()
      root.show(true, errorString)
    }
  }

  Timer {
    id: copiedTimer
    interval: 1500
    onTriggered: root.copied = false
  }

  Timer {
    id: hideTimer
    onTriggered: root.open = false
  }

  Rectangle {
    id: card
    x: Theme.shadowSize + (1 - root.progress) * 24
    y: Theme.shadowSize
    opacity: root.progress
    width: Math.min(Math.max(layout.implicitWidth + 28, 220), 460)
    height: layout.implicitHeight + 24
    radius: Theme.windowRadius
    color: Theme.bgLight
    border.width: 1
    border.color: root.failed ? Theme.red : Theme.border

    layer.enabled: true
    layer.effect: Shadow {}

    ColumnLayout {
      id: layout
      anchors.fill: parent
      anchors.margins: 12
      anchors.leftMargin: 14
      anchors.rightMargin: 14
      spacing: 6

      RowLayout {
        spacing: 8

        Text {
          text: root.failed ? "error" : "check_circle"
          color: root.failed ? Theme.red : Theme.green
          font.family: Theme.iconFontFamily
          font.pixelSize: 18
          font.variableAxes: { "wght": 500, "opsz": 20 }
        }

        Text {
          Layout.fillWidth: true
          text: root.failed ? "Quickshell reload failed" : "Quickshell reloaded"
          color: Theme.fg
          font.family: Theme.fontFamily
          font.weight: Font.Bold
          font.pixelSize: Theme.fontSize
        }

        Repeater {
          model: root.failed ? ["copy", "close"] : ["close"]

          delegate: Item {
            id: action
            required property string modelData
            implicitWidth: 24
            implicitHeight: 24

            Rectangle {
              anchors.fill: parent
              radius: width / 2
              color: actionHover.hovered ? Theme.bgHighlight : "transparent"
              Behavior on color { ColorAnimation { duration: 120 } }
            }

            Text {
              anchors.centerIn: parent
              text: action.modelData === "close" ? "close" : root.copied ? "check" : "content_copy"
              color: actionHover.hovered ? Theme.fg : Theme.fgDim
              font.family: Theme.iconFontFamily
              font.pixelSize: 16
              Behavior on color { ColorAnimation { duration: 120 } }
            }

            HoverHandler { id: actionHover; cursorShape: Qt.PointingHandCursor }
            TapHandler {
              onTapped: {
                if (action.modelData === "close") {
                  root.open = false
                  return
                }
                Quickshell.clipboardText = root.message.trim()
                root.copied = true
                copiedTimer.restart()
              }
            }
          }
        }
      }

      Text {
        Layout.fillWidth: true
        Layout.maximumWidth: 432
        visible: root.failed && root.message !== ""
        text: root.message.trim()
        color: Theme.fgMuted
        wrapMode: Text.Wrap
        maximumLineCount: 10
        elide: Text.ElideRight
        font.family: Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall
      }
    }

    HoverHandler {
      onHoveredChanged: {
        if (hovered) hideTimer.stop()
        else if (root.open) hideTimer.restart()
      }
    }
  }
}
