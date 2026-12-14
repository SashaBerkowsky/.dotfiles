import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs.themes

Row {
  id: root
  property string foreground
  spacing: 8

  Repeater{
    model: Hyprland.workspaces

    Text {
      color: root.foreground
      text: modelData.name ?? modelData.id
      font.family: Theme.fontFamily
      font.bold: true
    }
  }
}
