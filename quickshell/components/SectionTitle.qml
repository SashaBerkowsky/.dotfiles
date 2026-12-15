import QtQuick
import QtQuick.Layouts
import qs.themes

// Section heading for drawer columns; as tall as the calendar's month header
// so titles in neighbouring columns line up.
Text {
  Layout.preferredHeight: 28
  verticalAlignment: Text.AlignVCenter
  color: Theme.fg
  font.family: Theme.fontFamily
  font.weight: Theme.fontWeight
  font.pixelSize: Theme.fontSize
}
