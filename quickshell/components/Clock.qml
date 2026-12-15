import QtQuick
import qs.services
import qs.themes

Text {
  color: Theme.fg
  font.family: Theme.fontFamily
  font.pixelSize: Theme.fontSize
  font.weight: Theme.fontWeight
  text: Time.time
}
