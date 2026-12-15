import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.themes

ColumnLayout {
  id: root
  spacing: 12

  component UsageRow: RowLayout {
    id: row
    property string icon
    property string label
    property string detail
    property real used: 0

    Layout.fillWidth: true
    spacing: 10

    Text {
      Layout.alignment: Qt.AlignBottom
      text: row.icon
      color: Theme.fg
      font.family: Theme.iconFontFamily
      font.pixelSize: 18
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4

      RowLayout {
        Layout.fillWidth: true

        Text {
          text: row.label
          color: Theme.fgMuted
          font.family: Theme.fontFamily
          font.weight: Theme.fontWeight
          font.pixelSize: Theme.fontSizeSmall
        }

        Item { Layout.fillWidth: true }

        Text {
          text: row.detail
          color: Theme.fgDim
          font.family: Theme.fontFamily
          font.weight: Theme.fontWeight
          font.pixelSize: Theme.fontSizeSmall
          font.features: { "tnum": 1 }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 6
        radius: 3
        color: Theme.bgHighlight

        Rectangle {
          width: parent.width * row.used
          height: parent.height
          radius: 3
          color: row.used >= 0.9 ? Theme.red : row.used >= 0.75 ? Theme.yellow : Theme.blue
          Behavior on width { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
          Behavior on color { ColorAnimation { duration: Theme.animNormal } }
        }
      }
    }

    Text {
      Layout.alignment: Qt.AlignBottom
      Layout.preferredWidth: 34
      horizontalAlignment: Text.AlignRight
      text: Math.round(row.used * 100) + "%"
      color: Theme.fgDim
      font.family: Theme.fontFamily
      font.weight: Theme.fontWeight
      font.pixelSize: Theme.fontSizeSmall
      font.features: { "tnum": 1 }
    }
  }

  // Signed-in account, or how to sign in.
  RowLayout {
    visible: ClaudeUsage.auth !== null
    Layout.fillWidth: true
    spacing: 10

    Text {
      text: ClaudeUsage.loggedOut ? "warning" : "account_circle"
      color: ClaudeUsage.loggedOut ? Theme.yellow : Theme.fg
      font.family: Theme.iconFontFamily
      font.pixelSize: 18
    }

    Text {
      Layout.fillWidth: true
      text: ClaudeUsage.loggedOut ? "Not signed in to Claude Code"
          : ClaudeUsage.email || "Signed in"
      color: ClaudeUsage.loggedOut ? Theme.yellow : Theme.fgMuted
      font.family: Theme.fontFamily
      font.weight: Theme.fontWeight
      font.pixelSize: Theme.fontSizeSmall
      elide: Text.ElideRight
    }

    // Plan badge when signed in; the login command (click to copy) when not.
    Rectangle {
      visible: ClaudeUsage.loggedOut || ClaudeUsage.plan !== ""
      implicitWidth: badge.implicitWidth + 12
      implicitHeight: badge.implicitHeight + 4
      radius: height / 2
      color: copyHover.hovered && ClaudeUsage.loggedOut ? Theme.bgHighlight : Theme.bgLight
      Behavior on color { ColorAnimation { duration: 120 } }

      Text {
        id: badge
        anchors.centerIn: parent
        property bool copied: false
        text: !ClaudeUsage.loggedOut ? ClaudeUsage.plan
            : badge.copied ? "copied" : ClaudeUsage.loginCommand
        color: ClaudeUsage.loggedOut ? Theme.fg : Theme.fgDim
        font.family: ClaudeUsage.loggedOut ? "JetBrainsMono Nerd Font" : Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall

        Timer { id: copiedReset; interval: 1500; onTriggered: badge.copied = false }
      }

      HoverHandler {
        id: copyHover
        enabled: ClaudeUsage.loggedOut
        cursorShape: Qt.PointingHandCursor
      }
      TapHandler {
        enabled: ClaudeUsage.loggedOut
        onTapped: {
          Quickshell.clipboardText = ClaudeUsage.loginCommand
          badge.copied = true
          copiedReset.restart()
        }
      }
    }
  }

  UsageRow {
    icon: "schedule"
    label: "Session"
    detail: ClaudeUsage.resetIn(ClaudeUsage.session)
    used: ClaudeUsage.session.used
  }

  UsageRow {
    icon: "calendar_month"
    label: "Weekly"
    detail: ClaudeUsage.resetAt(ClaudeUsage.weekly)
    used: ClaudeUsage.weekly.used
  }

  Text {
    visible: !ClaudeUsage.available
    Layout.fillWidth: true
    text: "Usage appears after Claude Code's next reply"
    color: Theme.fgDim
    font.family: Theme.fontFamily
    font.weight: Theme.fontWeight
    font.pixelSize: Theme.fontSizeSmall
    elide: Text.ElideRight
  }
}
