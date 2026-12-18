import QtQuick
import qs.themes

// A notification's action buttons, shared by the drawer list and the popup.
// `reply` adds a leading Reply button for notifications with an inline reply.
// `numbered` shows the drawer's keys: Shift+Enter for Reply, 1–9 for the rest.
Flow {
  id: root
  property var actions: []
  property bool reply: false
  property bool numbered: false
  signal invoked(var action)
  signal replyRequested()

  spacing: 6

  Repeater {
    model: (root.reply ? [{ text: "Reply", isReply: true }] : []).concat(root.actions)

    delegate: Rectangle {
      id: chip
      required property var modelData
      required property int index
      readonly property bool isReply: chip.modelData.isReply === true
      // Key hint: Shift+Enter for Reply, else the action's 1–9 key.
      readonly property int number: chip.index + 1 - (root.reply ? 1 : 0)

      width: label.implicitWidth + 16
      height: 22
      radius: height / 2
      color: mouse.containsMouse ? Theme.bgHighlight : Theme.bg
      border.width: 1
      border.color: mouse.containsMouse ? Theme.blue : Theme.border

      Behavior on color { ColorAnimation { duration: 120 } }
      Behavior on border.color { ColorAnimation { duration: 120 } }

      Row {
        id: label
        anchors.centerIn: parent
        spacing: 6

        Text {
          visible: root.numbered && (chip.isReply || chip.number <= 9)
          text: chip.isReply ? "⇧↵" : chip.number
          color: Theme.fgDim
          font.family: Theme.fontFamily
          font.weight: Theme.fontWeight
          font.pixelSize: Theme.fontSizeSmall
        }

        Text {
          text: chip.modelData.text
          color: Theme.fg
          font.family: Theme.fontFamily
          font.weight: Theme.fontWeight
          font.pixelSize: Theme.fontSizeSmall
        }
      }

      MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (chip.isReply) root.replyRequested()
          else root.invoked(chip.modelData)
        }
      }
    }
  }
}
