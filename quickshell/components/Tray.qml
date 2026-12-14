import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Io

RowLayout {
  id: trayIcons
  spacing: 2

  Layout.alignment: Qt.AlignHCenter

  Repeater {
    model: SystemTray.items

    MouseArea {
      id: trayDelegate
      required property SystemTrayItem modelData

      Accessible.role: Accessible.Button
      Accessible.name: modelData.tooltipTitle || modelData.title || "System tray item"

      Layout.preferredWidth: 24
      Layout.preferredHeight: 24

      acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

      onClicked: (mouse) => {
        if (mouse.button === Qt.LeftButton) {
          modelData.activate()
        } else if (mouse.button === Qt.RightButton) {
          if (modelData.hasMenu) {
            menuAnchor.open()
          }
        } else if (mouse.button === Qt.MiddleButton) {
          modelData.secondaryActivate()
        }
      }

      IconImage {
        anchors.centerIn: parent
        source: trayDelegate.modelData.icon
        implicitSize: 16
      }

      QsMenuAnchor {
        id: menuAnchor
        menu: trayDelegate.modelData.menu

        anchor.window: trayDelegate.QsWindow.window
        anchor.adjustment: PopupAdjustment.Flip
        anchor.onAnchoring: {
          const window = trayDelegate.QsWindow.window;
          const widgetRect = window.contentItem.mapFromItem(
            trayDelegate, 0, trayDelegate.height,
            trayDelegate.width, trayDelegate.height);
            menuAnchor.anchor.rect = widgetRect;
          }
        }
      }
    }
}
