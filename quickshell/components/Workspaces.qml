import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs.themes

Row {
  id: root
  property string foreground
  property int dotSize: 5
  spacing: 8

  Repeater{
    model: Hyprland.workspaces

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
