import QtQuick
import qs.services
import qs.themes

Row {
  id: root
  property color color: Theme.fg

  spacing: 8

  Text {
    anchors.verticalCenter: parent.verticalCenter
    font.family: Theme.iconFontFamily
    color: root.color
    text: "schedule"
  }

  Text {
    anchors.verticalCenter: parent.verticalCenter
    font.family: Theme.fontFamily
    font.bold: true
    color: root.color
    text: Time.time
  }
}
