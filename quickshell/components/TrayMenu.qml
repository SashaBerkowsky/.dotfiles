import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.themes

PopupWindow {
  id: root
  property var menu
  property Item anchorItem
  property var parentMenu: null
  property int minWidth: 160
  property int maxWidth: 320
  property int maxHeight: 420

  property var openEntry: null
  property Item openRow: null

  readonly property bool isSubmenu: root.parentMenu !== null

  function open() {
    root.visible = true
  }

  function close() {
    root.visible = false
  }

  function closeInnermost() {
    if (submenu.item?.visible)
      submenu.item.closeInnermost()
    else if (root.parentMenu)
      root.parentMenu.openEntry = null
    else
      root.close()
  }

  function closeAll() {
    if (root.parentMenu)
      root.parentMenu.closeAll()
    else
      root.close()
  }

  function toggleSubmenu(entry, row) {
    if (root.openEntry === entry) {
      root.openEntry = null
      return
    }
    root.openEntry = null
    root.openRow = row
    root.openEntry = entry
  }

  onVisibleChanged: {
    if (!root.visible)
      root.openEntry = null
    if (root.isSubmenu)
      return
    if (root.visible) {
      if (DrawerManager.popup && DrawerManager.popup !== root)
        DrawerManager.popup.close()
      DrawerManager.popup = root
    } else {
      if (DrawerManager.popup === root)
        DrawerManager.popup = null
      root.anchorItem?.QsWindow.window?.refocus?.()
    }
  }

  anchor.item: root.anchorItem
  anchor.rect.x: !root.anchorItem ? 0
      : root.isSubmenu ? root.anchorItem.width + 12 : root.anchorItem.width / 2
  anchor.rect.y: !root.anchorItem ? 0
      : root.isSubmenu ? -6 : root.anchorItem.height + 6
  anchor.gravity: root.isSubmenu ? Edges.Bottom | Edges.Right : Edges.Bottom
  anchor.adjustment: PopupAdjustment.All
  color: "transparent"

  readonly property real widest: {
    let w = 0
    for (let i = 0; i < entries.count; i++)
      w = Math.max(w, entries.itemAt(i)?.implicitWidth ?? 0)
    return w
  }

  implicitWidth: Math.min(Math.max(root.widest + 12, root.minWidth), root.maxWidth)
  implicitHeight: Math.min(list.implicitHeight, root.maxHeight) + 12

  QsMenuOpener {
    id: opener
    menu: root.menu
  }

  Loader {
    id: submenu
    active: root.openEntry !== null
    source: "TrayMenu.qml"
    onLoaded: {
      item.parentMenu = root
      item.menu = root.openEntry
      item.anchorItem = root.openRow
      item.open()
    }
  }

  Item {
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => {
      if (event.key !== Qt.Key_Escape)
        return
      DrawerManager.popup?.closeInnermost()
      event.accepted = true
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: Theme.bgLight
    border.width: 1
    border.color: Theme.border
  }

  Flickable {
    id: scroller
    anchors.fill: parent
    anchors.margins: 6
    clip: true
    contentWidth: width
    contentHeight: list.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    onContentYChanged: root.openEntry = null

    Column {
      id: list
      width: scroller.width

      Repeater {
        id: entries
        model: opener.children

        Item {
          id: entry
          required property var modelData
          width: list.width
          implicitWidth: row.implicitWidth
          implicitHeight: entry.modelData.isSeparator ? 9 : row.implicitHeight

          Rectangle {
            visible: entry.modelData.isSeparator
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 1
            color: Theme.border
          }

          TrayMenuRow {
            id: row
            visible: !entry.modelData.isSeparator
            width: parent.width
            text: entry.modelData.text.replace(/_(?=.)/g, "")
            image: entry.modelData.icon
            enabled: entry.modelData.enabled
            checked: entry.modelData.buttonType !== QsMenuButtonType.None
                ? entry.modelData.checkState === Qt.Checked : undefined
            submenu: entry.modelData.hasChildren
            active: root.openEntry === entry.modelData
            onActivated: {
              if (entry.modelData.hasChildren) {
                root.toggleSubmenu(entry.modelData, row)
              } else {
                entry.modelData.triggered()
                root.closeAll()
              }
            }
          }
        }
      }
    }
  }
}
