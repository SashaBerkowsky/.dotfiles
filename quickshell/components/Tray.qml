import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray

RowLayout {
  spacing: 2
  Layout.alignment: Qt.AlignHCenter

  Repeater {
    model: SystemTray.items
    TrayItem {}
  }
}
