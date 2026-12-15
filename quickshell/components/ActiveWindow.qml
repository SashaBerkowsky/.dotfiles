import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.themes

Item {
  id: root
  property color color: Theme.fg
  property int maxTitleWidth: 400
  property int cornerGap: 4

  implicitWidth: leftCorner.implicitWidth + content.implicitWidth + rightCorner.implicitWidth + root.cornerGap * 2
  implicitHeight: content.implicitHeight + 10

  Behavior on implicitWidth {
    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
  }

  readonly property var workspace: Hyprland.focusedWorkspace
  readonly property var toplevel: Hyprland.activeToplevel
  readonly property bool hasWindow: toplevel !== null
      && toplevel.workspace === workspace
      && (workspace?.toplevels.values.length ?? 0) > 0
  readonly property var focused: root.hasWindow ? root.toplevel : null

  property var shown: null

  onFocusedChanged: swap.restart()
  Component.onCompleted: root.shown = root.focused

  Text {
    id: leftCorner
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    text: "┗"
    color: root.color
    font.family: "JetBrainsMono Nerd Font"
    font.bold: true
    font.pixelSize: 12
    lineHeight: 0.75
  }

  Text {
    id: rightCorner
    anchors.right: parent.right
    anchors.top: parent.top
    text: "┓"
    color: root.color
    font.family: "JetBrainsMono Nerd Font"
    font.bold: true
    font.pixelSize: 12
    lineHeight: 0.75
  }

  Row {
  id: content
  anchors.centerIn: parent
  spacing: 6
  transform: Translate { id: shift }

  SequentialAnimation {
    id: swap
    ParallelAnimation {
      NumberAnimation { target: content; property: "opacity"; to: 0; duration: 100; easing.type: Easing.InCubic }
      NumberAnimation { target: shift; property: "y"; to: -4; duration: 100; easing.type: Easing.InCubic }
    }
    ScriptAction {
      script: {
        root.shown = root.focused
        shift.y = 4
      }
    }
    ParallelAnimation {
      NumberAnimation { target: content; property: "opacity"; to: 1; duration: 180; easing.type: Easing.OutCubic }
      NumberAnimation { target: shift; property: "y"; to: 0; duration: 180; easing.type: Easing.OutCubic }
    }
  }

  Text {
    visible: root.shown !== null
    anchors.verticalCenter: parent.verticalCenter
    font.family: Theme.iconFontFamily
    font.pixelSize: Theme.fontSize
    color: root.color
    text: "tv_displays"
  }

  Text {
    anchors.verticalCenter: parent.verticalCenter
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    font.weight: root.shown === null ? Font.Bold : Theme.fontWeight
    width: Math.min(implicitWidth, root.maxTitleWidth)
    elide: Text.ElideRight
    color: root.color
    text: root.shown !== null ? " " + root.shown.title : Quickshell.env("USER")
  }
}
}
