pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

// Notification daemon (org.freedesktop.Notifications). Every notification stays
// in `list` (newest first) until dismissed; `popups` holds the ones currently
// shown as a popup. With `enabled` off, notifications only land in the list
// (critical ones still pop up). `enabled` survives restarts.
Singleton {
  id: root

  readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell"
  readonly property bool enabled: state.enabled
  readonly property var list: server.trackedNotifications.values.slice().reverse()
  property var popups: []
  property int unread: 0
  // Set while the drawer shows the list: new notifications skip the popup.
  property bool viewing: false
  // Notification id -> time received (ms), for the age shown in the list.
  property var times: ({})
  // Set by a popup's Reply button: the drawer opens with this one's reply box.
  property var replyTarget: null
  property real now: Date.now()
  // Milliseconds a popup stays up before it closes by itself (it stays in the
  // drawer). An app can ask for less, never more; critical ones stay up.
  property int popupTimeout: 2000

  readonly property string icon: !root.enabled ? "notifications_off"
      : root.unread > 0 ? "notifications_unread"
      : "notifications"

  onViewingChanged: {
    if (!root.viewing) return
    root.unread = 0
    root.popups = []
  }

  function toggle() {
    state.enabled = !state.enabled
    if (!state.enabled) root.popups = []
  }

  function isCritical(n) {
    return n.urgency === NotificationUrgency.Critical
  }

  // Services whose icon beats the sender's: their desktop apps (matched on the
  // app name or desktop entry) and their web versions, whose notifications come
  // from the browser (matched on the site address Chromium puts in the body).
  readonly property var services: [
    { app: /whatsapp|zapzap/i, site: /web\.whatsapp\.com/i, icons: ["whatsapp", "whatsapp-desktop", "com.rtosta.zapzap", "zapzap",
        // not in the active theme on this machine
        "/usr/share/icons/char-white/apps/scalable/whatsapp.svg"] },
    { app: /discord|vesktop|webcord/i, site: /discord\.com/i, icons: ["discord", "vesktop", "webcord"] },
    { app: /slack/i, site: /\.slack\.com/i, icons: ["slack", "com.slack.Slack"] },
    { app: /telegram/i, site: /web\.telegram\.org/i, icons: ["org.telegram.desktop", "telegram", "telegram-desktop"] },
    { app: /teams/i, site: /teams\.(microsoft|live)\.com/i, icons: ["teams-for-linux", "teams"] },
    { app: /signal/i, site: null, icons: ["signal-desktop", "org.signal.Signal", "signal"] },
    { app: /gmail/i, site: /mail\.google\.com/i, icons: ["gmail", "GMail-mail.google.com"] },
    { app: /element/i, site: /app\.element\.io/i, icons: ["element-desktop", "im.riot.Riot", "element"] },
    { app: /messenger/i, site: /messenger\.com/i, icons: ["messenger", "caprine"] },
    { app: /spotify/i, site: null, icons: ["spotify", "spotify-launcher", "com.spotify.Client"] },
  ]

  function iconPath(names) {
    for (const name of names) {
      if (!name) continue
      if (name.startsWith("file://")) return name
      if (name.startsWith("/")) return "file://" + name
      const path = Quickshell.iconPath(name, true)
      if (path !== "") return path
    }
    return ""
  }

  function service(n) {
    const app = n.appName + " " + n.desktopEntry
    const text = n.summary + " " + n.body
    return root.services.find(s => s.app.test(app) || (s.site?.test(text) ?? false)) ?? null
  }

  function desktopEntry(n) {
    if (n.desktopEntry !== "") {
      const entry = DesktopEntries.byId(n.desktopEntry)
      if (entry) return entry
    }
    if (n.appName === "") return null
    const name = n.appName.toLowerCase()
    return DesktopEntries.heuristicLookup(n.appName)
        ?? DesktopEntries.applications.values.find(e => e.name.toLowerCase() === name)
        ?? null
  }

  // Body without the site line browsers put first ("web.whatsapp.com").
  function body(n) {
    return n.body.replace(/^\s*(<a [^>]*>)?[\w-]+(\.[\w-]+)+(<\/a>)?\s*\n+/i, "")
  }

  // Icon for `n` as an image source ("" if none is found): the service it is
  // from, else its app_icon (a theme name or a path), else an icon sent as its
  // image (libnotify and notify-send -i do that), else its desktop entry's.
  function appIcon(n) {
    const sentIcon = n.image.startsWith("image://icon/") ? n.image.slice("image://icon/".length) : ""
    return root.iconPath((root.service(n)?.icons ?? [])
        .concat([n.appIcon, sentIcon, root.desktopEntry(n)?.icon ?? ""]))
  }

  // An image that is more than the app icon again (e.g. a sender's avatar).
  function hasImage(n) {
    return n.image !== "" && !n.image.startsWith("image://icon/")
  }

  function glyph(n) {
    return root.isCritical(n) ? "error" : "notifications"
  }

  // Actions other than the default one, which a click on the notification
  // runs, and the inline reply, which gets its own box.
  function actions(n) {
    return Array.from(n.actions).filter(a => a.identifier !== "default" && a.identifier !== "inline-reply")
  }

  // Opens what `n` is about and removes it: runs its default action (else an
  // Open / View / Show / Browse one, else its only one) and focuses the app's
  // window; with no action to run, launches the app if it has no window.
  function activate(n) {
    const all = Array.from(n.actions).filter(a => a.identifier !== "inline-reply")
    const action = all.find(a => a.identifier === "default")
        ?? all.find(a => /^(open|view|show|browse)/i.test(a.text))
        ?? (all.length === 1 ? all[0] : null)
    const resident = n.resident
    const entry = root.desktopEntry(n)
    focuser.entry = action ? null : entry
    focuser.command = [Quickshell.shellPath("scripts/find-window.sh"), "",
        n.desktopEntry, entry?.startupClass ?? "", entry?.id ?? "", n.appName]
    focuser.running = true
    // Invoking dismisses it, unless the app marked it resident.
    if (action) action.invoke()
    if (!action || resident) n.dismiss()
  }

  function clear() {
    for (const n of server.trackedNotifications.values.slice())
      n.dismiss()
  }

  function hidePopup(n) {
    root.popups = root.popups.filter(p => p !== n)
    if (n.transient) n.expire()
  }

  // Milliseconds a popup stays up; 0 keeps it until it is closed.
  function timeout(n) {
    if (root.isCritical(n)) return 0
    const requested = n.expireTimeout > 0 ? n.expireTimeout * 1000 : root.popupTimeout
    return Math.min(requested, root.popupTimeout)
  }

  function age(n) {
    const time = root.times[n.id]
    if (time === undefined) return ""
    const s = Math.max(0, (root.now - time) / 1000)
    if (s < 60) return "now"
    if (s < 3600) return Math.floor(s / 60) + "m"
    if (s < 86400) return Math.floor(s / 3600) + "h"
    return Math.floor(s / 86400) + "d"
  }

  function receive(n) {
    const silent = !root.enabled && !root.isCritical(n)
    // A transient notification that will not pop up has nothing left to show.
    if (n.transient && (silent || root.viewing)) return

    n.tracked = true
    root.times = Object.assign({}, root.times, { [n.id]: Date.now() })
    n.closed.connect(() => root.forget(n))
    if (root.viewing) return

    root.unread += 1
    if (!silent) root.popups = [n].concat(root.popups).slice(0, 3)
  }

  function forget(n) {
    root.popups = root.popups.filter(p => p !== n)
    const times = Object.assign({}, root.times)
    delete times[n.id]
    root.times = times
  }

  NotificationServer {
    id: server
    keepOnReload: true
    persistenceSupported: true
    bodySupported: true
    bodyMarkupSupported: true
    actionsSupported: true
    inlineReplySupported: true
    imageSupported: true
    onNotification: n => root.receive(n)
  }

  Process {
    id: focuser
    property var entry: null
    stdout: StdioCollector { id: window }
    onExited: {
      const address = window.text.trim()
      if (address) Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address}" })`)
      else focuser.entry?.execute()
    }
  }

  Timer {
    interval: 30000
    running: true
    repeat: true
    onTriggered: root.now = Date.now()
  }

  FileView {
    id: stateFile
    path: root.stateDir + "/notifications.json"
    blockLoading: true
    printErrors: false
    onAdapterUpdated: stateFile.writeAdapter()
    onLoadFailed: error => { if (error === FileViewError.FileNotFound) mkdir.running = true }

    JsonAdapter {
      id: state
      property bool enabled: true
    }
  }

  Process {
    id: mkdir
    command: ["mkdir", "-p", root.stateDir]
    onExited: stateFile.writeAdapter()
  }

  IpcHandler {
    target: "notifications"
    function toggle(): void { root.toggle() }
    function clear(): void { root.clear() }
  }
}
