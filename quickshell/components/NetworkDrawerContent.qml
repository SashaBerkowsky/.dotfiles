import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.services
import qs.themes

ColumnLayout {
  id: root
  property var editing: null
  property var pending: null
  property string error: ""

  readonly property var wired: Connectivity.wiredDevice?.network ?? null
  readonly property var items: (root.wired ? [root.wired] : []).concat(Connectivity.wifiNetworks)

  spacing: 8
  property bool active: false

  onActiveChanged: {
    if (root.active) {
      scanDelay.restart()
      return
    }
    scanDelay.stop()
    if (Connectivity.wifiDevice) Connectivity.wifiDevice.scannerEnabled = false
  }

  function reset() {
    root.editing = null
    root.error = ""
    list.currentIndex = 0
  }

  Timer {
    id: scanDelay
    interval: 300
    onTriggered: if (Connectivity.wifiDevice) Connectivity.wifiDevice.scannerEnabled = true
  }

  function activate(network) {
    if (network.connected)
      network.disconnect()
    else if (network === root.wired || network.known || !Connectivity.isSecured(network))
      network.connect()
    else
      root.edit(network, "")
  }

  function edit(network, error) {
    root.error = error
    root.editing = network
  }

  function submit(network, psk) {
    root.pending = network
    root.editing = null
    list.forceActiveFocus()
    network.connectWithPsk(psk)
  }

  function cancel() {
    root.editing = null
    list.forceActiveFocus()
  }

  DrawerHeader {
    Layout.fillWidth: true
    title: "Network"
    checked: Connectivity.wifiEnabled
    onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
  }


  DrawerList {
    id: list
    Layout.fillWidth: true
    placeholder: "Wi-Fi is off"
    loading: Connectivity.wifiEnabled && root.active
    items: root.items
    onActivated: network => root.activate(network)

    delegate: DrawerListRow {
      id: row
      required property var modelData
      readonly property bool isWired: modelData === root.wired
      readonly property bool isEditing: root.editing === modelData
      property bool reveal: false

      icon: row.isWired ? "lan" : Connectivity.wifiIcon(modelData.signalStrength)
      iconFilled: modelData.connected
      text: modelData.name
      status: modelData.stateChanging ? "Connecting…" : modelData.connected ? "Connected" : ""
      trailingIcon: !row.isWired && Connectivity.isSecured(modelData) ? "lock" : ""
      onClicked: root.activate(modelData)

      onIsEditingChanged: {
        if (!row.isEditing) return
        row.reveal = false
        input.text = ""
        input.forceActiveFocus()
      }

      Connections {
        target: row.modelData
        ignoreUnknownSignals: true

        function onConnectedChanged() {
          if (row.modelData.connected && root.pending === row.modelData)
            root.pending = null
        }

        function onConnectionFailed(reason) {
          if (row.isWired) return
          if (root.pending === row.modelData) {
            root.pending = null
            row.modelData.forget()
          }
          if (Connectivity.isSecured(row.modelData))
            root.edit(row.modelData, "Wrong password")
        }
      }

      Rectangle {
        visible: row.isEditing
        width: parent.width
        height: row.isEditing ? 30 : 0
        radius: 6
        color: Theme.bg
        border.width: 1
        border.color: root.error !== "" ? Theme.red : input.activeFocus ? Theme.blue : Theme.border

        TextInput {
          id: input
          anchors.fill: parent
          anchors.leftMargin: 10
          anchors.rightMargin: eye.width + 10
          verticalAlignment: TextInput.AlignVCenter
          echoMode: row.reveal ? TextInput.Normal : TextInput.Password
          passwordCharacter: "●"
          color: Theme.fg
          selectionColor: Theme.selection
          font.family: Theme.fontFamily
          font.pixelSize: row.reveal ? Theme.fontSize : 8
          font.letterSpacing: row.reveal ? 0 : 2
          clip: true

          Keys.onReturnPressed: root.submit(row.modelData, input.text)
          Keys.onEnterPressed: root.submit(row.modelData, input.text)
          Keys.onEscapePressed: root.cancel()
          Keys.onTabPressed: event => event.accepted = true
          onTextChanged: root.error = ""
        }

        Text {
          anchors.fill: input
          verticalAlignment: Text.AlignVCenter
          visible: input.text === ""
          text: root.error !== "" ? root.error : "Password"
          color: root.error !== "" ? Theme.red : Theme.fgDim
          font.family: Theme.fontFamily
          font.pixelSize: Theme.fontSize
          font.weight: Theme.fontWeight
        }

        Text {
          id: eye
          anchors.right: parent.right
          anchors.rightMargin: 8
          anchors.verticalCenter: parent.verticalCenter
          text: row.reveal ? "visibility_off" : "visibility"
          color: eyeHover.hovered ? Theme.fg : Theme.fgDim
          font.family: Theme.iconFontFamily
          font.pixelSize: 16

          Behavior on color { ColorAnimation { duration: 120 } }

          HoverHandler { id: eyeHover; cursorShape: Qt.PointingHandCursor }

          MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            onClicked: row.reveal = !row.reveal
          }
        }
      }

    }
  }
}
