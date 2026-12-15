pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root
  property string time

  Process {
    id: dateProc
    command: ["env", "LC_TIME=C", "date", "+%a %b %-d  %-I:%M %p"]
    running: true

    stdout: StdioCollector {
      onStreamFinished: root.time = this.text.trim()
    }
  }

  Timer {
    interval: 1000
    running: true
    repeat: true
    onTriggered: dateProc.running = true
  }
}
