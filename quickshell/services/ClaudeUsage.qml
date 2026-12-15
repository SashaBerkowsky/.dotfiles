pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Claude subscription usage, cached by scripts/claude-statusline.sh each time
// Claude Code redraws its status line.
Singleton {
  id: root

  property real now: Date.now() / 1000
  property var data: null

  readonly property bool available: root.data !== null
  readonly property var session: root.parseWindow(root.data?.five_hour)
  readonly property var weekly: root.parseWindow(root.data?.seven_day)
  readonly property real updatedAt: root.data?.updated_at ?? 0

  // A window whose reset time has passed has started over at 0%.
  function parseWindow(w) {
    if (!w || w.resets_at <= root.now)
      return { used: 0, resetsAt: 0 }
    return { used: Math.max(0, Math.min(100, w.used_percentage)) / 100, resetsAt: w.resets_at }
  }

  function duration(seconds) {
    const m = Math.max(0, Math.round(seconds / 60))
    const d = Math.floor(m / 1440), h = Math.floor(m % 1440 / 60), min = m % 60
    if (d > 0) return d + "d " + h + "h"
    if (h > 0) return h + "h " + min + "m"
    return min + "m"
  }

  function resetIn(w) {
    return w.resetsAt > 0 ? "resets in " + root.duration(w.resetsAt - root.now) : "not started"
  }

  function resetAt(w) {
    if (w.resetsAt <= 0) return "not started"
    const date = new Date(w.resetsAt * 1000)
    const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    const h = date.getHours() % 12 || 12
    const min = date.getMinutes()
    return "resets " + days[date.getDay()] + " " + h + (min ? ":" + String(min).padStart(2, "0") : "")
        + (date.getHours() < 12 ? " AM" : " PM")
  }

  FileView {
    id: file
    path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/claude-usage.json"
    watchChanges: true
    printErrors: false
    onFileChanged: file.reload()
    onLoaded: {
      try { root.data = JSON.parse(file.text()) } catch (e) {}
    }
  }

  Timer {
    interval: 30000
    running: true
    repeat: true
    onTriggered: {
      root.now = Date.now() / 1000
      file.reload()
    }
  }
}
