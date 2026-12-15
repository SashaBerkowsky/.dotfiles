import QtQuick
import QtQuick.Layouts
import qs.themes

Item {
  id: root
  required property int index
  property string icon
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

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: root.ListView.view.currentIndex = root.index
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

    Text {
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
