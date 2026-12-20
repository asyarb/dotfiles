.pragma library

// Hyprland addresses come with or without the 0x prefix depending on the source.
function normalizeAddress(address) {
  var value = String(address || "").trim().toLowerCase()
  if (!value) return ""
  return value.indexOf("0x") === 0 ? value : "0x" + value
}

// Move an address to the front of the most-recently-used list.
function touch(mru, address, limit) {
  var a = normalizeAddress(address)
  if (!a) return mru
  var next = [a]
  for (var i = 0; i < mru.length && next.length < (limit || 256); i++) {
    if (mru[i] !== a) next.push(mru[i])
  }
  return next
}

// How recently a window was used: its place in our own list, then Hyprland's
// focus history for windows focused before the shell started watching.
function windowRank(window, mru) {
  var index = mru.indexOf(window.address)
  if (index !== -1) return index
  var history = typeof window.focusHistoryID === "number" && window.focusHistoryID >= 0
    ? window.focusHistoryID : 100000
  return mru.length + history
}

// Group windows by app, most recently used app first. Each app's windows are
// most recently used first too, so windows[0] is the one to bring forward.
function buildApps(windows, mru) {
  var byApp = {}
  var order = []
  for (var i = 0; i < windows.length; i++) {
    var w = windows[i]
    if (!w || !w.appId || !w.address) continue
    var rank = windowRank(w, mru)
    var app = byApp[w.appId]
    if (!app) {
      app = { appId: w.appId, rank: rank, windows: [] }
      byApp[w.appId] = app
      order.push(app)
    }
    app.windows.push({ address: w.address, title: w.title, minimized: !!w.minimized, rank: rank })
    if (rank < app.rank) app.rank = rank
  }
  for (var j = 0; j < order.length; j++) {
    order[j].windows.sort(function(a, b) { return a.rank - b.rank })
  }
  order.sort(function(a, b) { return a.rank - b.rank || (a.appId < b.appId ? -1 : 1) })
  return order
}

// The app to land on when the switcher opens: the previous app going forward,
// the least recent going back, the only one when there is just one.
function initialIndex(count, delta) {
  if (count <= 1) return 0
  return delta > 0 ? 1 : count - 1
}

function wrap(index, count) {
  if (count <= 0) return 0
  return ((index % count) + count) % count
}
