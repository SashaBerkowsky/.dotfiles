import QtQuick
import QtQuick.Layouts
import qs.themes

Item {
  id: root
  required property int index
  property string icon
  // Image shown in place of `icon` (e.g. an app icon), when set.
  property string image: ""
  property bool iconFilled: false
  property string text
  property string status
  property string trailingIcon
  property int rowHeight: ListView.view?.rowHeight ?? Theme.rowHeight
  default property alias extra: extraContainer.data
  signal clicked()

  width: ListView.view?.width ?? 0
  height: root.rowHeight + (extraContainer.height > 0 ? extraContainer.height + 8 : 0)
  clip: true

  Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

  // Hovering selects the row, but only when the pointer moved: rows that slide
  // under a still pointer (one expanding or collapsing) keep the selection.
  function hoverSelect() {
    const view = root.ListView.view
    const p = mouse.mapToGlobal(mouse.mouseX, mouse.mouseY)
    if (Math.abs(p.x - view.lastHover.x) < 1 && Math.abs(p.y - view.lastHover.y) < 1) return
    view.lastHover = p
    view.currentIndex = root.index
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: root.hoverSelect()
    onPositionChanged: root.hoverSelect()
    onClicked: {
      root.ListView.view.currentIndex = root.index
      root.clicked()
    }
  }

  RowLayout {
    id: line
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: 8
    anchors.rightMargin: 8
    height: root.rowHeight
    spacing: 8

    Image {
      id: image
      visible: root.image !== "" && status !== Image.Error
      Layout.preferredWidth: 16
      Layout.preferredHeight: 16
      source: root.image
      sourceSize.width: 32
      sourceSize.height: 32
      asynchronous: true
    }

    Text {
      visible: !image.visible
      text: root.icon
      color: Theme.fg
      font.family: Theme.iconFontFamily
      font.pixelSize: 16
      font.variableAxes: { "wght": 500, "opsz": 20, "FILL": root.iconFilled ? 1 : 0 }
    }

    Text {
      Layout.fillWidth: true
      text: root.text
      elide: Text.ElideRight
      color: Theme.fg
      font.family: Theme.fontFamily
      font.weight: Theme.fontWeight
      font.pixelSize: Theme.fontSize
    }

    Text {
      visible: root.status !== ""
      text: root.status
      color: Theme.fgDim
      font.family: Theme.fontFamily
      font.weight: Theme.fontWeight
      font.pixelSize: Theme.fontSizeSmall
    }

    Text {
      visible: root.trailingIcon !== ""
      text: root.trailingIcon
      color: Theme.fgDim
      font.family: Theme.iconFontFamily
      font.pixelSize: 14
    }
  }

  Item {
    id: extraContainer
    anchors.top: line.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: 8
    anchors.rightMargin: 8
    height: childrenRect.height
  }
}
