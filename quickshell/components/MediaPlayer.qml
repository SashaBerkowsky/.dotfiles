import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.services
import qs.themes

RowLayout {
  id: root
  readonly property var player: Audio.player

  spacing: 12
  transform: Translate { id: slide }

  property var lastPlayer: null

  onPlayerChanged: {
    if (root.lastPlayer && root.player && root.lastPlayer !== root.player) {
      const players = Audio.players
      switchIn.dir = players.indexOf(root.player) > players.indexOf(root.lastPlayer) ? 1 : -1
      switchIn.restart()
    }
    root.lastPlayer = root.player
  }

  ParallelAnimation {
    id: switchIn
    property int dir: 1
    NumberAnimation { target: slide; property: "x"; from: 20 * switchIn.dir; to: 0; duration: 240; easing.type: Easing.OutCubic }
    NumberAnimation { target: root; property: "opacity"; from: 0; to: 1; duration: 240; easing.type: Easing.OutCubic }
  }

  Timer {
    interval: 1000
    running: root.player?.isPlaying ?? false
    repeat: true
    onTriggered: root.player.positionChanged()
  }

  ClippingRectangle {
    Layout.preferredWidth: 80
    Layout.preferredHeight: 80
    radius: 12
    color: Theme.bgHighlight

    Text {
      anchors.centerIn: parent
      visible: art.status !== Image.Ready
      text: "music_note"
      color: Theme.fgDim
      font.family: Theme.iconFontFamily
      font.pixelSize: 32
    }

    Image {
      id: art
      anchors.fill: parent
      source: root.player?.trackArtUrl ?? ""
      fillMode: Image.PreserveAspectCrop
      asynchronous: true
      sourceSize.width: 160
      sourceSize.height: 160
    }
  }

  ColumnLayout {
    Layout.fillWidth: true
    spacing: 2

    // Track title: scrolls in a loop when it's too wide to fit.
    Item {
      id: titleBox
      readonly property real gap: 40
      readonly property real speed: 40 // px per second
      readonly property bool overflowing: title.implicitWidth > width

      Layout.fillWidth: true
      implicitWidth: title.implicitWidth
      implicitHeight: title.implicitHeight
      clip: true

      Row {
        id: marquee
        spacing: titleBox.gap

        Text {
          id: title
          text: root.player?.trackTitle || "Nothing playing"
          onTextChanged: titleBox.resetScroll()
          color: root.player ? Theme.fg : Theme.fgDim
          font.family: Theme.fontFamily
          font.weight: Font.Bold
          font.pixelSize: Theme.fontSize
        }

        Text {
          visible: titleBox.overflowing
          text: title.text
          color: title.color
          font: title.font
        }
      }

      SequentialAnimation {
        id: scroll
        running: titleBox.overflowing && titleBox.visible
        loops: Animation.Infinite
        onRunningChanged: if (!running) marquee.x = 0

        PauseAnimation { duration: 1500 }
        NumberAnimation {
          target: marquee
          property: "x"
          from: 0
          to: -(title.implicitWidth + titleBox.gap)
          duration: (title.implicitWidth + titleBox.gap) / titleBox.speed * 1000
        }
      }

      function resetScroll() {
        marquee.x = 0
        if (scroll.running) scroll.restart()
      }
    }

    Text {
      Layout.fillWidth: true
      visible: text !== ""
      text: root.player ? (root.player.trackArtist || root.player.identity || "") : ""
      elide: Text.ElideRight
      color: Theme.fgDim
      font.family: Theme.fontFamily
      font.weight: Theme.fontWeight
      font.pixelSize: Theme.fontSizeSmall
    }

    RowLayout {
      Layout.fillWidth: true
      Layout.topMargin: 2
      spacing: 4

      Repeater {
        model: [
          { icon: "skip_previous", action: "previous", enabled: root.player?.canGoPrevious ?? false },
          { icon: root.player?.isPlaying ? "pause" : "play_arrow", action: "toggle", enabled: root.player?.canTogglePlaying ?? false },
          { icon: "skip_next", action: "next", enabled: root.player?.canGoNext ?? false }
        ]

        delegate: Item {
          id: control
          required property var modelData
          implicitWidth: 26
          implicitHeight: 26
          opacity: modelData.enabled ? 1 : 0.4

          Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: controlHover.hovered && control.modelData.enabled ? Theme.bgHighlight : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
          }

          Text {
            anchors.centerIn: parent
            text: control.modelData.icon
            color: Theme.fg
            font.family: Theme.iconFontFamily
            font.pixelSize: 20
          }

          HoverHandler { id: controlHover; cursorShape: Qt.PointingHandCursor }
          TapHandler {
            enabled: control.modelData.enabled
            onTapped: {
              const p = root.player
              if (control.modelData.action === "previous") p.previous()
              else if (control.modelData.action === "next") p.next()
              else p.togglePlaying()
            }
          }
        }
      }

      Item { Layout.fillWidth: true }

      Text {
        visible: !!(root.player?.lengthSupported && root.player.length > 0)
        text: root.format(root.player?.position ?? 0) + " / " + root.format(root.player?.length ?? 0)
        color: Theme.fgDim
        font.family: Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall
        font.features: { "tnum": 1 }
      }
    }

    Row {
      Layout.alignment: Qt.AlignHCenter
      Layout.topMargin: 2
      visible: Audio.players.length > 1
      spacing: 4

      Repeater {
        model: Audio.players

        delegate: Rectangle {
          id: dot
          required property var modelData
          readonly property bool current: modelData === root.player

          anchors.verticalCenter: parent.verticalCenter
          width: current ? 12 : 6
          height: 6
          radius: 3
          color: current ? Theme.fg : Theme.fgDim

          Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
          Behavior on color { ColorAnimation { duration: 200 } }

          MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: Audio.touch(dot.modelData)
          }
        }
      }
    }
  }

  function format(seconds) {
    const s = Math.max(0, Math.floor(seconds))
    return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
  }
}
