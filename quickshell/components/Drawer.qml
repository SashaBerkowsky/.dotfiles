import Quickshell
import Quickshell.Io
import QtQuick
import qs.themes

PanelWindow {
  id: root
  property bool isOpen: false
  property string name: "drawer"
  property int drawerWidth: 320
  property int verticalPadding: 24
  property int horizontalPadding: 24

  readonly property int targetHeight: contentContainer.childrenRect.height + root.verticalPadding

  exclusiveZone: 0
  implicitWidth: root.drawerWidth
  implicitHeight: root.isOpen ? root.targetHeight : 0

  IpcHandler {
    target: root.name

    function toggle(): void { root.isOpen = !root.isOpen }
    function open(): void { root.isOpen = true }
    function close(): void { root.isOpen = false }
  }

  Rectangle {
    anchors.fill: parent
    clip: true
    color: Theme.bg

    Item {
      id: slideWrapper
      width: parent.width
      height: root.targetHeight

      Behavior on height {
        NumberAnimation {
          duration: 300
          easing.type: Easing.OutCubic
        }
      }

      Item {
        id: contentContainer
        anchors.fill: parent
        anchors.topMargin: root.verticalPadding / 2
        anchors.leftMargin: root.horizontalPadding
        anchors.rightMargin: root.horizontalPadding
      }
    }
  }

  default property alias content: contentContainer.data
}
