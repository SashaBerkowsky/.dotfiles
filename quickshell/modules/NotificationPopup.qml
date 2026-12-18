import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.themes

// New notifications drop out of the bar under the tooltip icons as a small
// drawer on the focused monitor, newest on top (at most 3). A click opens it
// (its action, then the app's window) and removes it, right click dismisses, the close button only hides the popup
// (it stays in the drawer). Hovering pauses the timeouts.
PanelWindow {
  id: root
  readonly property int cardWidth: 320
  readonly property int padding: 10
  readonly property int flare: Theme.radius
  readonly property int maxHeight: 560
  // The tooltip drawer opens in the same spot.
  readonly property bool open: Notifications.popups.length > 0 && !TooltipManager.isOpen
  readonly property bool shown: root.open || root.progress > 0

  property real progress: root.open ? 1 : 0
  Behavior on progress { NumberAnimation { duration: Theme.animSlow; easing.type: Easing.OutCubic } }

  // Held while closing so the panel slides up at its last size.
  property int closingHeight: 0
  onOpenChanged: if (!root.open) root.closingHeight = panel.height

  screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
  visible: root.shown
  color: "transparent"
  exclusiveZone: 0
  WlrLayershell.namespace: "qs-notifications"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

  anchors {
    top: true
    right: true
  }

  // Fixed size so the window never resizes mid-animation; the mask keeps the
  // empty part click-through.
  implicitWidth: Theme.shadowSize + root.cardWidth + root.flare * 2 + (Theme.gapsOut - root.flare)
  implicitHeight: root.maxHeight
  mask: Region { item: panel }

  Item {
    id: panel
    x: Theme.shadowSize
    width: root.cardWidth + root.flare * 2
    height: root.open ? Math.min(cards.contentHeight + root.padding * 2, root.maxHeight - Theme.shadowSize)
        : root.closingHeight
    y: -(1 - root.progress) * (panel.height + Theme.shadowSize)
    visible: root.shown

    Behavior on height {
      enabled: root.open
      NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
    }

    DrawerShape {
      anchors.fill: parent
      flareRadius: root.flare
      layer.enabled: true
      layer.effect: Shadow {}
    }

    // The list keeps its full height so every card is created and measured;
    // this clips it to the panel while the panel grows and shrinks.
    Item {
      x: root.flare + root.padding
      y: root.padding
      width: root.cardWidth - root.padding * 2
      height: Math.max(0, panel.height - root.padding * 2)
      clip: true

      ListView {
        id: cards
        width: parent.width
        height: root.maxHeight - Theme.shadowSize - root.padding * 2
        interactive: false
        spacing: 8
        model: ScriptModel { values: Notifications.popups }

        add: Transition {
          ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animNormal; easing.type: Easing.OutCubic }
            NumberAnimation { property: "x"; from: 24; to: 0; duration: Theme.animNormal; easing.type: Easing.OutCubic }
          }
        }
        remove: Transition {
          ParallelAnimation {
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.animNormal; easing.type: Easing.OutCubic }
            NumberAnimation { property: "x"; to: 24; duration: Theme.animNormal; easing.type: Easing.OutCubic }
          }
        }
        displaced: Transition {
          NumberAnimation { properties: "x,y"; duration: Theme.animNormal; easing.type: Easing.OutCubic }
          NumberAnimation { property: "opacity"; to: 1; duration: Theme.animNormal }
        }

        delegate: Item {
          id: card
          required property var modelData
          readonly property var n: modelData
          readonly property bool critical: Notifications.isCritical(n)
          readonly property var actions: Notifications.actions(n)
        readonly property string icon: Notifications.appIcon(n)

          width: ListView.view.width
          height: content.implicitHeight + 20

          Timer {
            interval: Notifications.timeout(card.n)
            running: interval > 0 && root.open && !hover.hovered
            onTriggered: Notifications.hidePopup(card.n)
          }

          HoverHandler { id: hover }

          Rectangle {
            anchors.fill: parent
            radius: Theme.rowRadius + 2
            color: hover.hovered ? Theme.bgHighlight : Theme.bgLight
            border.width: 1
            border.color: card.critical ? Theme.red : Theme.border
            Behavior on color { ColorAnimation { duration: 120 } }
          }

          MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: event => {
              if (event.button === Qt.RightButton) card.n.dismiss()
              else Notifications.activate(card.n)
            }
          }

          RowLayout {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            anchors.leftMargin: 12
            spacing: 10

            Image {
              id: appIcon
              Layout.alignment: Qt.AlignTop
              Layout.preferredWidth: 20
              Layout.preferredHeight: 20
              visible: card.icon !== "" && status !== Image.Error
              source: card.icon
              sourceSize.width: 40
              sourceSize.height: 40
              asynchronous: true
            }

            Text {
              Layout.alignment: Qt.AlignTop
              visible: !appIcon.visible
              text: Notifications.glyph(card.n)
              color: card.critical ? Theme.red : Theme.blue
              font.family: Theme.iconFontFamily
              font.pixelSize: 18
              font.variableAxes: { "wght": 500, "opsz": 20, "FILL": 1 }
            }

            ColumnLayout {
              Layout.fillWidth: true
              Layout.alignment: Qt.AlignTop
              spacing: 4

              RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                  Layout.fillWidth: true
                  text: card.n.summary || card.n.appName
                  elide: Text.ElideRight
                  color: Theme.fg
                  font.family: Theme.fontFamily
                  font.weight: Font.Bold
                  font.pixelSize: Theme.fontSize
                }

                Text {
                  visible: card.n.summary !== "" && card.n.appName !== ""
                  text: card.n.appName
                  color: Theme.fgDim
                  font.family: Theme.fontFamily
                  font.weight: Theme.fontWeight
                  font.pixelSize: Theme.fontSizeSmall
                }

                Item {
                  implicitWidth: 18
                  implicitHeight: 18

                  Text {
                    anchors.centerIn: parent
                    text: "close"
                    color: closeMouse.containsMouse ? Theme.fg : Theme.fgDim
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 16
                    Behavior on color { ColorAnimation { duration: 120 } }
                  }

                  MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifications.hidePopup(card.n)
                  }
                }
              }

              Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: Notifications.body(card.n)
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                color: Theme.fgMuted
                font.family: Theme.fontFamily
                font.weight: Theme.fontWeight
                font.pixelSize: Theme.fontSizeSmall
              }

              NotificationActions {
                Layout.fillWidth: true
                Layout.topMargin: 2
                visible: card.actions.length > 0 || card.n.hasInlineReply
                actions: card.actions
                reply: card.n.hasInlineReply
                onInvoked: action => action.invoke()
                // The popup takes no keyboard focus, so the reply is typed in the drawer.
                onReplyRequested: {
                  Notifications.replyTarget = card.n
                  Notifications.hidePopup(card.n)
                  TooltipManager.toggle("notifications")
                }
              }
            }

            Image {
              Layout.alignment: Qt.AlignTop
              Layout.preferredWidth: 40
              Layout.preferredHeight: 40
              visible: Notifications.hasImage(card.n) && status === Image.Ready
              source: Notifications.hasImage(card.n) ? card.n.image : ""
              sourceSize.width: 80
              sourceSize.height: 80
              fillMode: Image.PreserveAspectCrop
              asynchronous: true
            }
          }
        }
      }
    }
  }
}
