import QtQuick
import QtQuick.Layouts
import qs.themes

RowLayout {
  id: root
  property string title
  property bool checked
  signal toggled()

  Text {
    Layout.fillWidth: true
    leftPadding: 8
    text: root.title
    color: Theme.fg
    font.family: Theme.fontFamily
    font.weight: Font.Bold
    font.pixelSize: Theme.fontSizeTitle
  }

  Rectangle {
    id: track
    implicitWidth: 34
    implicitHeight: 18
    radius: height / 2
    color: root.checked ? Theme.blue : Theme.bg
    border.width: 1
    border.color: root.checked ? Theme.blue : Theme.border

    Behavior on color { ColorAnimation { duration: 180 } }
    Behavior on border.color { ColorAnimation { duration: 180 } }

    Rectangle {
      width: 12
      height: 12
      radius: 6
      anchors.verticalCenter: parent.verticalCenter
      x: root.checked ? track.width - width - 3 : 3
      color: root.checked ? Theme.bg : Theme.fgDim

      Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
      Behavior on color { ColorAnimation { duration: 180 } }
    }

    MouseArea {
      anchors.fill: parent
      anchors.margins: -4
      cursorShape: Qt.PointingHandCursor
      onClicked: root.toggled()
    }
  }
}
