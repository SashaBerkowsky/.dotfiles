import QtQuick
import qs.services
import qs.themes

Text {
  id: clock
  font.family: Theme.fontFamily
  font.bold: true
  text: Time.time
}
