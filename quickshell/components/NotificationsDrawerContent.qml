import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

// Notification history: j/k, arrows or Tab to move, Enter or a click to open
// it (its action, then the app's window) and remove it, Shift+Enter to reply inline (apps that support it), 1–9 for
// the selected notification's other actions, Backspace / Delete to dismiss,
// Shift+Backspace to dismiss them all.
FocusScope {
  id: root
  property bool active: false
  // Notification whose reply box is open.
  property var replying: null
  implicitHeight: column.implicitHeight

  // Rows inserted above keep the old selection; start from the newest, or
  // from the one a popup's Reply button asked for.
  onActiveChanged: {
    if (!root.active) return
    root.reset()
    const target = Notifications.replyTarget
    Notifications.replyTarget = null
    const index = target ? Notifications.list.indexOf(target) : -1
    if (index < 0) return
    list.currentIndex = index
    // After the drawer has handed focus to the list.
    Qt.callLater(() => root.openReply(target))
  }

  Binding {
    target: Notifications
    property: "viewing"
    value: root.active
  }

  function reset() {
    root.replying = null
    list.currentIndex = 0
    list.positionViewAtBeginning()
  }

  function activate(n) {
    Notifications.activate(n)
    DrawerManager.close()
  }

  function openReply(n) {
    if (n?.hasInlineReply) root.replying = n
  }

  function sendReply(n, text) {
    if (text.trim() === "") return
    n.sendInlineReply(text)
    root.closeReply()
  }

  function closeReply() {
    root.replying = null
    list.forceActiveFocus()
  }

  function invoke(action) {
    action.invoke()
    DrawerManager.close()
  }

  Keys.onPressed: event => {
    const n = list.selectedItem
    const i = event.key - Qt.Key_1
    if (!n || i < 0 || i > 8) return
    const actions = Notifications.actions(n)
    if (i >= actions.length) return
    root.invoke(actions[i])
    event.accepted = true
  }

  ColumnLayout {
    id: column
    anchors.left: parent.left
    anchors.right: parent.right
    spacing: 8

    DrawerHeader {
      Layout.fillWidth: true
      title: "Notifications"
      checked: Notifications.enabled
      onToggled: Notifications.toggle()
    }

    DrawerList {
      id: list
      Layout.fillWidth: true
      focus: true
      maxRows: 7
      items: Notifications.list
      placeholder: "No notifications"
      onActivated: n => root.activate(n)
      onRemoveRequested: n => n.dismiss()
      onClearRequested: Notifications.clear()
      previewable: true
      onPreviewRequested: n => root.openReply(n)
      onCurrentIndexChanged: if (root.replying) root.closeReply()

      add: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animNormal; easing.type: Easing.OutCubic }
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

      delegate: DrawerListRow {
        id: row
        required property var modelData
        readonly property bool selected: row.ListView.isCurrentItem
        readonly property var actions: Notifications.actions(modelData)
        readonly property bool isReplying: root.replying === modelData

        icon: Notifications.glyph(modelData)
        image: Notifications.appIcon(modelData)
        iconFilled: Notifications.isCritical(modelData)
        trailingIcon: modelData.hasInlineReply ? "reply" : ""
        text: modelData.summary || modelData.appName
        status: [modelData.summary ? modelData.appName : "", Notifications.age(modelData)]
            .filter(s => s !== "").join(" · ")
        onClicked: root.activate(modelData)

        onIsReplyingChanged: {
          if (!row.isReplying) return
          input.text = ""
          input.forceActiveFocus()
        }

        // One line of the body; the selected row shows all of it and its actions.
        Column {
          x: 24
          width: parent.width - 24
          spacing: 6

          Text {
            width: parent.width
            visible: text !== ""
            text: Notifications.body(row.modelData)
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            maximumLineCount: row.selected ? 6 : 1
            elide: Text.ElideRight
            color: Theme.fgMuted
            font.family: Theme.fontFamily
            font.weight: Theme.fontWeight
            font.pixelSize: Theme.fontSizeSmall
          }

          NotificationActions {
            readonly property bool shown: row.selected && !row.isReplying
                && (row.actions.length > 0 || row.modelData.hasInlineReply)
            width: parent.width
            height: shown ? implicitHeight : 0
            opacity: shown ? 1 : 0
            visible: shown || height > 0
            clip: true
            Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            actions: row.actions
            reply: row.modelData.hasInlineReply
            numbered: true
            onInvoked: action => root.invoke(action)
            onReplyRequested: root.openReply(row.modelData)
          }

          // Inline reply box, styled like the Wi-Fi password field.
          Rectangle {
            width: parent.width
            height: row.isReplying ? 30 : 0
            opacity: row.isReplying ? 1 : 0
            // Visible at once so the input can take focus while it grows.
            visible: row.isReplying || height > 0
            clip: true
            Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            radius: 6
            color: Theme.bg
            border.width: 1
            border.color: input.activeFocus ? Theme.blue : Theme.border

            TextInput {
              id: input
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: send.width + 14
              verticalAlignment: TextInput.AlignVCenter
              color: Theme.fg
              selectionColor: Theme.selection
              font.family: Theme.fontFamily
              font.weight: Theme.fontWeight
              font.pixelSize: Theme.fontSize
              clip: true

              Keys.onReturnPressed: root.sendReply(row.modelData, input.text)
              Keys.onEnterPressed: root.sendReply(row.modelData, input.text)
              Keys.onEscapePressed: root.closeReply()
              // Keep keys the input does not use from reaching the list, where
              // they would move the selection or dismiss the notification.
              Keys.onPressed: event => {
                if ([Qt.Key_Tab, Qt.Key_Backtab, Qt.Key_Up, Qt.Key_Down].includes(event.key)
                    || ([Qt.Key_Backspace, Qt.Key_Delete].includes(event.key) && input.text === ""))
                  event.accepted = true
              }
            }

            Text {
              anchors.fill: input
              verticalAlignment: Text.AlignVCenter
              visible: input.text === ""
              text: row.modelData.inlineReplyPlaceholder || "Reply"
              color: Theme.fgDim
              font.family: Theme.fontFamily
              font.weight: Theme.fontWeight
              font.pixelSize: Theme.fontSize
            }

            Text {
              id: send
              anchors.right: parent.right
              anchors.rightMargin: 8
              anchors.verticalCenter: parent.verticalCenter
              text: "send"
              color: sendHover.hovered ? Theme.blue : Theme.fgDim
              font.family: Theme.iconFontFamily
              font.pixelSize: 16
              Behavior on color { ColorAnimation { duration: 120 } }

              HoverHandler { id: sendHover; cursorShape: Qt.PointingHandCursor }

              MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                onClicked: root.sendReply(row.modelData, input.text)
              }
            }
          }
        }
      }
    }

    RowLayout {
      Layout.fillWidth: true
      Layout.leftMargin: 8
      Layout.rightMargin: 8
      visible: list.count > 0

      Item { Layout.fillWidth: true }

      Text {
        text: "Clear all"
        color: clearHover.hovered ? Theme.red : Theme.fgDim
        font.family: Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall
        Behavior on color { ColorAnimation { duration: 120 } }

        HoverHandler { id: clearHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: Notifications.clear() }
      }
    }
  }
}
