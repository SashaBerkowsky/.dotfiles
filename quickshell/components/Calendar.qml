import QtQuick
import QtQuick.Layouts
import qs.themes

ColumnLayout {
  id: root

  // Height to fill; the day cells grow to fit it (never below 32px).
  property int targetHeight: 0
  readonly property int chromeHeight: header.implicitHeight + weekdays.implicitHeight + root.spacing * 2
  readonly property int cellSize: root.targetHeight > 0
      ? Math.max(32, Math.floor((root.targetHeight - root.chromeHeight) / 6)) : 32
  property var today: new Date()
  property int viewYear: today.getFullYear()
  property int viewMonth: today.getMonth()
  property var selected: today

  readonly property var firstCell: {
    const first = new Date(viewYear, viewMonth, 1)
    return new Date(viewYear, viewMonth, 1 - first.getDay())
  }

  spacing: 6

  function sameDay(a, b) {
    return !!a && !!b
      && a.getFullYear() === b.getFullYear()
      && a.getMonth() === b.getMonth()
      && a.getDate() === b.getDate()
  }

  function shift(n) {
    const d = new Date(viewYear, viewMonth + n, 1)
    viewYear = d.getFullYear()
    viewMonth = d.getMonth()
    slideIn.dir = n
    slideIn.restart()
  }

  function reset() {
    selected = today
    const n = (today.getFullYear() - viewYear) * 12 + today.getMonth() - viewMonth
    if (n !== 0) shift(n)
  }

  Timer {
    interval: 60000
    running: true
    repeat: true
    onTriggered: {
      const now = new Date()
      if (!root.sameDay(now, root.today)) root.today = now
    }
  }

  WheelHandler {
    onWheel: event => root.shift(event.angleDelta.y > 0 ? -1 : 1)
  }

  RowLayout {
    id: header
    Layout.fillWidth: false
    Layout.preferredWidth: root.cellSize * 7

    Text {
      id: monthLabel
      Layout.fillWidth: true
      leftPadding: 6
      transform: Translate { id: monthSlide }
      text: Qt.locale("en_US").standaloneMonthName(root.viewMonth) + " " + root.viewYear
      color: Theme.fg
      font.family: Theme.fontFamily
      font.weight: Font.Bold
      font.pixelSize: Theme.fontSizeTitle

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.reset()
      }
    }

    Repeater {
      model: [{ icon: "chevron_left", step: -1 }, { icon: "chevron_right", step: 1 }]

      delegate: Item {
        required property var modelData
        implicitWidth: 28
        implicitHeight: 28

        Rectangle {
          anchors.fill: parent
          radius: width / 2
          color: navHover.hovered ? Theme.bgHighlight : "transparent"
          Behavior on color { ColorAnimation { duration: 120 } }
        }

        Text {
          anchors.centerIn: parent
          text: modelData.icon
          color: Theme.fg
          font.family: Theme.iconFontFamily
          font.pixelSize: 20
        }

        HoverHandler { id: navHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: root.shift(modelData.step) }
      }
    }
  }

  Row {
    id: weekdays
    Repeater {
      model: ["S", "M", "T", "W", "T", "F", "S"]

      delegate: Text {
        required property string modelData
        width: root.cellSize
        horizontalAlignment: Text.AlignHCenter
        text: modelData
        color: Theme.fgDim
        font.family: Theme.fontFamily
        font.weight: Theme.fontWeight
        font.pixelSize: Theme.fontSizeSmall
      }
    }
  }

  Grid {
    id: grid
    columns: 7
    transform: Translate { id: slide }

    ParallelAnimation {
      id: slideIn
      property int dir: 1
      NumberAnimation { target: slide; property: "x"; from: 16 * Math.sign(slideIn.dir); to: 0; duration: 200; easing.type: Easing.OutCubic }
      NumberAnimation { target: grid; property: "opacity"; from: 0; to: 1; duration: 200; easing.type: Easing.OutCubic }
      NumberAnimation { target: monthSlide; property: "x"; from: 16 * Math.sign(slideIn.dir); to: 0; duration: 220; easing.type: Easing.OutCubic }
      NumberAnimation { target: monthLabel; property: "opacity"; from: 0; to: 1; duration: 220; easing.type: Easing.OutCubic }
    }

    Repeater {
      model: 42

      delegate: Item {
        id: cell
        required property int index
        readonly property var date: new Date(root.firstCell.getFullYear(), root.firstCell.getMonth(), root.firstCell.getDate() + index)
        readonly property bool inMonth: date.getMonth() === root.viewMonth
        readonly property bool isToday: root.sameDay(date, root.today)
        readonly property bool isSelected: root.sameDay(date, root.selected)

        width: root.cellSize
        height: root.cellSize

        Rectangle {
          anchors.centerIn: parent
          width: root.cellSize - 4
          height: width
          radius: width / 2
          color: cell.isToday ? Theme.blue
               : cell.isSelected ? Theme.selection
               : dayHover.hovered ? Theme.bgHighlight
               : "transparent"
          Behavior on color { ColorAnimation { duration: 120 } }
        }

        Text {
          anchors.centerIn: parent
          text: cell.date.getDate()
          color: cell.isToday ? Theme.bg : cell.inMonth ? Theme.fg : Theme.fgDim
          font.family: Theme.fontFamily
          font.weight: cell.isToday ? Font.Bold : Theme.fontWeight
          font.pixelSize: root.cellSize >= 38 ? Theme.fontSize : 13
        }

        HoverHandler { id: dayHover; cursorShape: Qt.PointingHandCursor }
        TapHandler {
          onTapped: {
            const d = cell.date
            root.selected = d
            if (!cell.inMonth) root.shift((d.getFullYear() - root.viewYear) * 12 + d.getMonth() - root.viewMonth)
          }
        }
      }
    }
  }
}
