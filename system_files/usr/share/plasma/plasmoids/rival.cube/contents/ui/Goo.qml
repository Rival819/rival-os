// Black-and-purple liquid that carries the app manager between the desktop and the taskbar.
// t = 0: the whole panel shape at `from`.  t = 1: all of it swallowed at `to`.
import QtQuick
Canvas {
  id: goo
  property real t: 0
  property rect from: Qt.rect(0, 0, 100, 100)
  property point to: Qt.point(0, 0)
  property var drops: []
  onTChanged: requestPaint()
  onFromChanged: seed()
  Component.onCompleted: seed()
  // the river everything pours along: a curve from the middle of the panel to the button
  function spine(s, u) {
    const ax = from.x + from.width / 2, ay = from.y + from.height / 2
    const mx = to.x - ax, my = to.y - ay, len = Math.max(1, Math.hypot(mx, my))
    const bend = len * .2 + 22 * Math.sin(u * 8)
    const cx = ax + mx * .45 + my / len * bend, cy = ay + my * .45 - mx / len * bend
    const k = 1 - s, w = Math.sin(Math.PI * s) * 16 * Math.sin(s * 11 - u * 16)
    return { x: k * k * ax + 2 * k * s * cx + s * s * to.x - my / len * w,
             y: k * k * ay + 2 * k * s * cy + s * s * to.y + mx / len * w }
  }
  function smooth(v) { v = Math.max(0, Math.min(1, v)); return v * v * (3 - 2 * v) }
  function seed() {
    const cols = 9, rows = 11, list = []
    const dx = from.width / cols, dy = from.height / rows
    const ax = from.x + from.width / 2, ay = from.y + from.height / 2
    let far = 1, near = 1e9
    for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) {
      const x = from.x + (i + .5) * dx, y = from.y + (j + .5) * dy
      const d = Math.hypot(x - to.x, y - to.y)
      far = Math.max(far, d); near = Math.min(near, d)
      list.push({ x: x, y: y, ox: x - ax, oy: y - ay, d: d, r: Math.max(dx, dy) * .82, n: Math.sin(i * 12.9 + j * 78.2) })
    }
    for (const p of list) p.lag = .3 * (p.d - near) / Math.max(1, far - near)   // closest drops leave first
    drops = list; requestPaint()
  }
  function at(p, u) {
    const gather = smooth((u - .03) / .3)                  // the panel balls up...
    const q = Math.max(0, Math.min(1, (u - p.lag - .24) / .5))
    const e = q * q * (1.6 - .6 * q)                       // ...then is sucked down the river
    const c = spine(e, u)
    const squeeze = (1 - .5 * gather) * Math.pow(1 - e, 1.6)
    const melt = Math.sin(Math.PI * Math.min(1, u * 1.5))
    const gone = q >= 1 ? Math.max(0, 1 - (u - p.lag - .74) * 7) : 1
    return { x: c.x + p.ox * squeeze + 9 * melt * Math.sin(u * 21 + p.n * 9) * (1 - e),
             y: c.y + p.oy * squeeze + 9 * melt * Math.cos(u * 17 + p.n * 7) * (1 - e),
             r: p.r * (1 - .62 * e) * (1 + .3 * melt * p.n) * gone }
  }
  onPaint: {
    const c = getContext("2d")
    c.reset()
    if (t <= 0 || t >= 1) return
    const now = drops.map(p => at(p, t))
    // the neck joining the blob to the button, fat at the blob and thin at the tip
    const head = Math.min(1, smooth((t - .14) / .3))       // how far it has reached
    const tail = smooth((t - .62) / .34)                   // how much has been swallowed
    const neck = []
    for (let i = 0; i <= 44; i++) {
      const s = tail + (head - tail) * i / 44, q = spine(s, t)
      const r = head > 0 ? (6 + 30 * Math.pow(1 - s, 1.5) + 5 * Math.sin(s * 19 - t * 30)) * (1 - smooth((t - .86) / .14)) : 0
      neck.push({ x: q.x, y: q.y, r: r })
    }
    // drawn three times, fat to thin: leaves one glossy outline round the whole mass
    for (const pass of [[7, "rgba(157,78,221,0.45)"], [3.5, "#b45cff"], [0, "#10061c"]]) {
      const g = pass[0]
      c.fillStyle = pass[1]; c.strokeStyle = pass[1]
      for (const a of now.concat(neck)) {
        if (a.r < .8) continue
        c.beginPath(); c.arc(a.x, a.y, a.r + g, 0, 2 * Math.PI); c.fill()
      }
      // thin whips lashing out ahead of the neck
      const lash = Math.sin(Math.PI * Math.max(0, Math.min(1, (t - .06) / .62)))
      c.lineCap = "round"
      for (let k = 0; k < 4 && lash > .05; k++) {
        const a = now[(k * 29 + 11) % now.length]
        const end = spine(Math.min(1, head + .16 + .05 * k), t)
        c.lineWidth = 6 * lash + g * 2
        c.beginPath(); c.moveTo(a.x, a.y)
        c.quadraticCurveTo((a.x + end.x) / 2 + 80 * Math.sin(k * 2.1 + t * 11), (a.y + end.y) / 2 + 60 * Math.cos(k * 1.7 + t * 9), end.x, end.y)
        c.stroke()
        c.beginPath(); c.arc(end.x, end.y, 6 * lash + g, 0, 2 * Math.PI); c.fill()
      }
    }
    // wet highlights
    c.fillStyle = "rgba(224,170,255,0.5)"
    for (let i = 4; i < now.length; i += 13) {
      const a = now[i]
      if (a.r < 6) continue
      c.beginPath(); c.arc(a.x - a.r * .3, a.y - a.r * .35, a.r * .14, 0, 2 * Math.PI); c.fill()
    }
  }
}
