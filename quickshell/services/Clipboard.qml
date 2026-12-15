pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Clipboard history. `wl-paste --watch` runs scripts/clipboard.sh on every
// change, which stores the entry and keeps index.json newest first.
Singleton {
  id: root

  readonly property string dir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/qs-clipboard"
  readonly property string script: Quickshell.shellPath("scripts/clipboard.sh")
  property var entries: []

  function copy(entry) {
    run(["sh", "-c", 'wl-copy --type "$1" < "$2"', "sh", entry.mime, root.dir + "/" + entry.id])
  }

  function remove(entry) {
    run([root.script, "delete", entry.id])
  }

  function clear() {
    run([root.script, "clear"])
  }

  function run(command) {
    Quickshell.execDetached(command)
  }

  function age(time) {
    const s = Math.max(0, Date.now() / 1000 - time)
    if (s < 60) return "now"
    if (s < 3600) return Math.floor(s / 60) + "m"
    if (s < 86400) return Math.floor(s / 3600) + "h"
    return Math.floor(s / 86400) + "d"
  }

  function size(bytes) {
    if (bytes < 1024) return bytes + " B"
    if (bytes < 1024 * 1024) return Math.round(bytes / 1024) + " KB"
    return (bytes / 1024 / 1024).toFixed(1) + " MB"
  }

  // Restarts if wl-paste ever exits (e.g. the compositor restarted).
  Process {
    id: watcher
    command: ["wl-paste", "--watch", root.script, "store"]
    running: true
    onRunningChanged: if (!running) restart.start()
  }

  Timer {
    id: restart
    interval: 2000
    onTriggered: watcher.running = true
  }

  Timer {
    id: retry
    interval: 2000
    onTriggered: file.reload()
  }

  FileView {
    id: file
    path: root.dir + "/index.json"
    watchChanges: true
    printErrors: false
    onFileChanged: file.reload()
    // index.json may not exist until the first clipboard change is stored.
    onLoadFailed: retry.start()
    onLoaded: {
      try { root.entries = JSON.parse(file.text()) } catch (e) {}
    }
  }
}
