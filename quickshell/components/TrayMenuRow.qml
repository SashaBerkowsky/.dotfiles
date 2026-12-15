import Quickshell.Widgets
import QtQuick
import qs.themes

MouseArea {
  id: root
  property string text
  property string icon
  property string image
  property var checked
  property bool submenu: false
  property bool active: false
  signal activated()

  readonly property bool hasLeading: root.checked !== undefined || root.icon !== "" || root.image !== ""
  readonly property real reserved: 16 + (root.hasLeading ? 24 : 0) + (root.submenu ? 24 : 0)

  readonly property bool highlighted: (hover.hovered || root.active) && root.enabled
  property color textColor: root.highlighted ? Theme.bgLight : root.enabled ? Theme.fg : Theme.fgDim

  Behavior on textColor {
    ColorAnimation { duration: 120 }
  }

  implicitWidth: label.implicitWidth + root.reserved
  implicitHeight: 26
  onClicked: if (root.enabled) root.activated()

  HoverHandler {
    id: hover
  }

  Rectangle {
    anchors.fill: parent
    radius: 4
    color: Theme.fg
    opacity: root.highlighted ? 1 : 0

    Behavior on opacity {
      NumberAnimation { duration: 120 }
    }
  }

  Row {
    id: content
    anchors.left: parent.left
    anchors.leftMargin: 8
    anchors.verticalCenter: parent.verticalCenter
    spacing: 8

    Text {
      visible: root.checked !== undefined || root.icon !== ""
      anchors.verticalCenter: parent.verticalCenter
      font.family: Theme.iconFontFamily
      font.pixelSize: 16
      color: root.textColor
      text: root.icon !== "" ? root.icon
          : root.checked ? "check_box" : "check_box_outline_blank"
    }

    IconImage {
      visible: root.image !== "" && root.icon === ""
      anchors.verticalCenter: parent.verticalCenter
      implicitSize: 16
      source: root.image
    }

    Text {
      id: label
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, root.width - root.reserved)
      elide: Text.ElideRight
      font.family: Theme.fontFamily
      font.weight: Theme.fontWeight
      font.pixelSize: Theme.fontSize
      color: root.textColor
      text: root.text
    }
  }

  Text {
    visible: root.submenu
    anchors.right: parent.right
    anchors.rightMargin: 4
    anchors.verticalCenter: parent.verticalCenter
    font.family: Theme.iconFontFamily
    font.pixelSize: 16
    color: root.highlighted ? Theme.bgLight : Theme.fgDim
    text: "chevron_right"
  }
}
