import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// macOS-style app switcher. Hyprland (hypr/alttab.lua) drives it: global
// shortcuts asyarb-alttab:next / prev on Alt+Tab / Alt+Shift+Tab, and IPC
// commit when Alt is released, cancel on Alt+Escape. The overlay never takes
// keyboard focus, so the focused window and its focus history stay put.
Item {
  id: root

  property var shell: null
  property var manifest: null

  // `opened` is the shell's "is it showing" flag; `switching` is true from the
  // first Alt+Tab until Alt comes up, including the moment before it shows.
  property bool opened: false
  property bool switching: false
  property var apps: []
  property int selectedIndex: 0

  // Window addresses, most recently focused first.
  property var mru: []

  readonly property string minimizedWorkspace: "special:minimized"

  // Shell plugin hooks. The switcher is driven by its shortcuts, not summon().
  function open(payloadJson) {}
  function close() { root.cancel() }

  function snapshot() {
    var out = []
    var toplevels = Hyprland.toplevels.values
    for (var i = 0; i < toplevels.length; i++) {
      var t = toplevels[i]
      var wl = t.wayland
      if (!wl || !wl.appId) continue
      // Dialogs come along with their parent window.
      if (wl.parent) continue
      var ipc = t.lastIpcObject || {}
      out.push({
        address: Model.normalizeAddress(t.address),
        appId: String(wl.appId),
        title: String(t.title || ""),
        minimized: !!t.workspace && t.workspace.name === root.minimizedWorkspace,
        focusHistoryID: ipc.focusHistoryID
      })
    }
    return out
  }

  function entryFor(appId) {
    // Web apps and many others name their window class in StartupWMClass.
    var values = DesktopEntries.applications.values
    for (var i = 0; i < values.length; i++) {
      if (String(values[i].startupClass || "") === appId) return values[i]
    }
    return DesktopEntries.heuristicLookup(appId)
  }

  function iconFor(entry, appId) {
    var candidates = [entry ? String(entry.icon || "") : "", appId, appId.toLowerCase(), "application-x-executable"]
    for (var i = 0; i < candidates.length; i++) {
      var name = candidates[i]
      if (!name) continue
      if (name.charAt(0) === "/") return "file://" + name
      var themed = Quickshell.iconPath(name, true)
      if (themed.length > 0) return themed
    }
    return ""
  }

  function decorate(list) {
    for (var i = 0; i < list.length; i++) {
      var entry = root.entryFor(list[i].appId)
      list[i].name = entry && entry.name ? String(entry.name) : list[i].appId
      list[i].icon = root.iconFor(entry, list[i].appId)
    }
    return list
  }

  function step(delta) {
    if (!root.switching) {
      var list = Model.buildApps(root.snapshot(), root.mru)
      if (list.length === 0) return
      root.apps = root.decorate(list)
      root.selectedIndex = Model.initialIndex(list.length, delta)
      root.switching = true
      // A quick tap swaps straight away without flashing the switcher.
      revealTimer.restart()
      return
    }
    root.selectedIndex = Model.wrap(root.selectedIndex + delta, root.apps.length)
    root.opened = true
  }

  function commit() {
    if (!root.switching) return
    var app = root.apps[root.selectedIndex]
    root.reset()
    if (app) root.activate(app)
  }

  function cancel() {
    root.reset()
  }

  function reset() {
    revealTimer.stop()
    root.switching = false
    root.opened = false
  }

  function choose(index) {
    root.selectedIndex = index
    root.commit()
  }

  function activate(app) {
    var window = app.windows[0]
    if (!window) return
    var address = Model.normalizeAddress(window.address)
    if (!/^0x[0-9a-f]+$/.test(address)) return
    var target = "window = \"address:" + address + "\""
    if (window.minimized) {
      // Bring a minimized window back to the workspace in front of the user,
      // as the dock does.
      var monitor = Hyprland.focusedMonitor
      var workspace = monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : -1
      if (workspace >= 1)
        Hyprland.dispatch("hl.dsp.window.move({ workspace = \"" + workspace + "\", " + target + " })")
    }
    // hypr/alttab.lua focuses it without warping the cursor to its middle.
    Hyprland.dispatch("alttab_focus(\"" + address + "\")")
  }

  function noteFocus() {
    var t = Hyprland.activeToplevel
    if (t && t.address) root.mru = Model.touch(root.mru, t.address)
  }

  Component.onCompleted: {
    // Seed lastIpcObject (focusHistoryID) for windows focused before we loaded.
    Hyprland.refreshToplevels()
    root.noteFocus()
  }

  Connections {
    target: Hyprland
    function onActiveToplevelChanged() { root.noteFocus() }
  }

  Timer {
    id: revealTimer
    interval: 120
    repeat: false
    onTriggered: if (root.switching) root.opened = true
  }

  GlobalShortcut {
    appid: "asyarb-alttab"
    name: "next"
    description: "App switcher: next app"
    onPressed: root.step(1)
  }

  GlobalShortcut {
    appid: "asyarb-alttab"
    name: "prev"
    description: "App switcher: previous app"
    onPressed: root.step(-1)
  }

  // Commit and cancel come from Hyprland's Alt-release and Alt+Escape binds.
  // A global shortcut sent from a release bind never reaches us, so these go
  // over the shell's socket: omarchy-shell asyarb.alttab commit.
  ShellIpc {
    target: "asyarb.alttab"
    function commit(): void { root.commit() }
    function cancel(): void { root.cancel() }
  }

  // ------------------------------------------------------------------- UI

  readonly property color background: Commons.Color.menu.background
  readonly property color foreground: Commons.Color.menu.text
  readonly property color border: Commons.Color.menu.border
  readonly property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  readonly property color selectedBackground: Commons.Color.menu.selectedBackground

  readonly property int tilePadding: Style.spacing.xl
  readonly property int tileGap: Style.spacing.md
  readonly property int cardPadding: Style.spacing.panelPadding
  readonly property int maxIconSize: Style.space(72)
  readonly property int minIconSize: Style.space(32)
  readonly property int iconSize: {
    var count = Math.max(1, root.apps.length)
    var available = panel.width - Style.gapsOut * 4 - root.cardPadding * 2
    var perTile = (available - root.tileGap * (count - 1)) / count - root.tilePadding * 2
    return Math.max(root.minIconSize, Math.min(root.maxIconSize, Math.floor(perTile)))
  }
  readonly property int tileSize: root.iconSize + root.tilePadding * 2

  OverlayWindow {
    id: panel
    shown: root.opened
    shownKeyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "asyarb-alttab"

    // Clicking outside the switcher closes it.
    MouseArea {
      anchors.fill: parent
      onClicked: root.cancel()
    }

    BorderSurface {
      id: card
      anchors.centerIn: parent
      width: Math.min(parent.width - Style.gapsOut * 4, column.implicitWidth + contentLeftInset + contentRightInset)
      height: column.implicitHeight + contentTopInset + contentBottomInset
      radius: Style.cornerRadius
      color: root.background
      borderSpec: root.borderSpec
      padding: root.cardPadding

      MouseArea { anchors.fill: parent; onClicked: {} }

      Column {
        id: column
        x: card.contentLeftInset
        y: card.contentTopInset
        width: card.width - card.contentLeftInset - card.contentRightInset
        spacing: Style.spacing.lg

        Row {
          id: row
          anchors.horizontalCenter: parent.horizontalCenter
          spacing: root.tileGap

          Repeater {
            model: root.apps

            Rectangle {
              id: tile
              required property var modelData
              required property int index
              readonly property bool selected: index === root.selectedIndex

              width: root.tileSize
              height: root.tileSize
              radius: Style.cornerRadius
              color: selected ? root.selectedBackground : "transparent"

              Image {
                anchors.centerIn: parent
                width: root.iconSize
                height: root.iconSize
                source: tile.modelData.icon
                sourceSize.width: root.iconSize * 2
                sourceSize.height: root.iconSize * 2
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                asynchronous: false
              }

              // A dot per extra window, like the dock's running indicators.
              Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Math.max(2, Style.spacing.xs)
                spacing: Style.spacing.xs
                visible: tile.modelData.windows.length > 1
                Repeater {
                  model: Math.min(tile.modelData.windows.length, 5)
                  Rectangle {
                    width: Math.max(3, Style.space(4))
                    height: width
                    radius: width / 2
                    color: root.foreground
                    opacity: 0.6
                  }
                }
              }

              MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: root.selectedIndex = tile.index
                onClicked: root.choose(tile.index)
              }
            }
          }
        }

        Text {
          width: parent.width
          horizontalAlignment: Text.AlignHCenter
          textFormat: Text.PlainText
          elide: Text.ElideRight
          text: {
            var app = root.apps[root.selectedIndex]
            if (!app) return ""
            var title = app.windows.length > 0 ? app.windows[0].title : ""
            return title && title !== app.name ? app.name + "  —  " + title : app.name
          }
          color: root.foreground
          font.family: Style.font.menuFamily
          font.pixelSize: Style.font.body
        }
      }
    }
  }
}
