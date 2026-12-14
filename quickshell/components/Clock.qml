import QtQuick
import qs.services

Text {
  id: clock
  font.family: "JetbrainsMono Nerd Font Mono"
  font.bold: true
  text: Time.time
}
