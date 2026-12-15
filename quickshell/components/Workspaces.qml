import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import qs.themes

Item {
  id: root
  property string foreground
  property int dotSize: 5
  property int spacing: 8
  property bool specialOpen: false

  implicitWidth: specialSlot.width + list.implicitWidth
  implicitHeight: list.implicitHeight

  Process {
    running: true
    command: ["hyprctl", "monitors", "-j"]
    stdout: StdioCollector {
      onStreamFinished: root.specialOpen = JSON.parse(this.text).some(m => m.specialWorkspace?.name)
    }
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "activespecial")
        root.specialOpen = event.data.split(",")[0] !== ""
    }
  }

  Item {
    id: specialSlot
    width: root.specialOpen ? special.implicitWidth + 4 + root.spacing : 0
    height: list.implicitHeight
    anchors.verticalCenter: parent.verticalCenter
    clip: true

    Behavior on width {
      NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }

    Text {
      id: special
      x: 2
      anchors.verticalCenter: parent.verticalCenter
      color: root.foreground
      text: "H"
      font.family: Theme.fontFamily
      font.bold: true
      font.pixelSize: 16
      opacity: root.specialOpen ? 1 : 0
      scale: root.specialOpen ? 1 : 0.4

      Behavior on opacity { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
      Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: Hyprland.dispatch('hl.dsp.workspace.toggle_special("magic")')
    }
  }

  Row {
    id: list
    x: specialSlot.width
    spacing: root.spacing

    Repeater {
      model: ScriptModel {
        values: Hyprland.workspaces.values.filter(w => w.id >= 0).sort((a, b) => a.id - b.id)
      }

      Item {
        id: workspace
        required property var modelData
        readonly property bool active: modelData.focused

        implicitWidth: workspace.active ? label.implicitWidth : root.dotSize
        implicitHeight: label.implicitHeight + 4

        Behavior on implicitWidth {
          NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
        }

        MouseArea {
          anchors.fill: parent
          anchors.leftMargin: -root.spacing / 2
          anchors.rightMargin: -root.spacing / 2
          cursorShape: Qt.PointingHandCursor
          onClicked: workspace.modelData.activate()
        }

        Rectangle {
          anchors.centerIn: label
          width: root.dotSize
          height: root.dotSize
          radius: root.dotSize / 2
          color: root.foreground
          opacity: workspace.active ? 0 : 1
          scale: workspace.active ? 0.3 : 1

          Behavior on opacity {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
          }
          Behavior on scale {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
          }
        }

        Text {
          id: label
          anchors.top: parent.top
          anchors.horizontalCenter: parent.horizontalCenter
          color: root.foreground
          text: workspace.modelData.name ?? workspace.modelData.id
          font.family: Theme.fontFamily
          font.pixelSize: Theme.fontSize
          font.bold: true
          opacity: workspace.active ? 1 : 0
          scale: workspace.active ? 1 : 0.4

          Behavior on opacity {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
          }
          Behavior on scale {
            NumberAnimation { duration: 260; easing.type: Easing.OutBack }
          }
        }

        Rectangle {
          anchors.bottom: parent.bottom
          anchors.horizontalCenter: parent.horizontalCenter
          height: 2
          radius: 1
          width: workspace.active ? label.implicitWidth + 4 : 0
          color: root.foreground
          opacity: workspace.active ? 1 : 0

          Behavior on width {
            NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
          }
          Behavior on opacity {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
          }
        }
      }
    }
  }
}
