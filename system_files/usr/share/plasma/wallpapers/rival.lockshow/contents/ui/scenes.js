.pragma library
var W = 1280, H = 720
function rnd(a, b) { return a + Math.random() * (b - a) }
function pick(a) { return a[Math.floor(Math.random() * a.length)] }
function box(c, col, x, y, w, h) { c.fillStyle = col; c.fillRect(x, y, w, h) }
function dot(c, col, x, y, r) { c.fillStyle = col; c.beginPath(); c.arc(x, y, Math.max(0.1, r), 0, 7); c.fill() }
function line(c, col, wid, pts) { c.strokeStyle = col; c.lineWidth = wid; c.beginPath(); c.moveTo(pts[0], pts[1]); for (var i = 2; i < pts.length; i += 2) c.lineTo(pts[i], pts[i+1]); c.stroke() }
function poly(c, col, pts) { c.fillStyle = col; c.beginPath(); c.moveTo(pts[0], pts[1]); for (var i = 2; i < pts.length; i += 2) c.lineTo(pts[i], pts[i+1]); c.closePath(); c.fill() }
function text(c, s, x, y, size, col) { c.fillStyle = col; c.font = "bold " + size + "px sans-serif"; c.textAlign = "center"; c.fillText(s, x, y) }
function sparks(s, x, y, col, n, v) { for (var i = 0; i < n && s.p.length < 260; i++) s.p.push({x: x, y: y, vx: rnd(-v, v), vy: rnd(-v, v/2), l: rnd(0.4, 1.2), col: col, r: rnd(2, 5)}) }
function particles(s, dt) { for (var i = s.p.length - 1; i >= 0; i--) { var p = s.p[i]; p.x += p.vx*dt; p.y += p.vy*dt; p.vy += 500*dt; p.l -= dt; if (p.l <= 0) s.p.splice(i, 1) } }
function drawParticles(s, c) { for (var i = 0; i < s.p.length; i++) { var p = s.p[i]; box(c, p.col, p.x, p.y, p.r, p.r) } }

function make(n) {
  var s = {n: n, t: 0, marks: [], p: []}
  ;[makeBlobs, makeBases, makeRunner][n](s)
  return s
}
function background(s, c) { [bgBlobs, bgBases, function() {}][s.n](s, c) }
function damage(s, c) { while (s.marks.length) s.marks.shift()(c) }
function step(s, dt) { s.t += dt; particles(s, dt); [stepBlobs, stepBases, stepRunner][s.n](s, dt) }
function frame(s, c) { [drawBlobs, drawBases, drawRunner][s.n](s, c); drawParticles(s, c) }

// ---------------- 1. VIRUS BLOB WAR ----------------
var SAY = ["oops", "YEET!", "my bad", "BOOM?", "segfault!", "nom nom", "lag!!", "git blame", "hehe", "OW", "ctrl+z!!", "i am the update"]
function makeBlobs(s) {
  s.icons = []; var names = ["Steam", "Games", "Discord", "Trash", "Clips", "OBS", "Homework", "Mods", "Saves", "Music", "Maps", "Docs"]
  for (var i = 0; i < names.length; i++) s.icons.push({x: 60 + (i % 3)*110 + (i >= 6 ? 860 : 0), y: 70 + (Math.floor(i/3) % 2)*120 + (i % 6 >= 3 ? 0 : 0), name: names[i], hp: 3, col: ["#7b2cbf","#2c7bbf","#bf2c6a","#2cbf6a"][i % 4]})
  s.icons.forEach(function(ic, k) { ic.x = (k < 6 ? 70 : 950) + (k % 3)*105; ic.y = 80 + Math.floor((k % 6)/3)*130 })
  s.b = []; for (var j = 0; j < 14; j++) s.b.push(newBlob(j % 2))
  s.bombs = []; s.boom = []; s.crack = 20
}
function newBlob(team) { return {team: team, x: rnd(40, W-40), y: -30, vx: rnd(30, 80)*(Math.random() < 0.5 ? -1 : 1), vy: 0, floor: pick([680, 680, 560, 430, 330]), r: rnd(17, 25), fire: rnd(1, 5), say: "", sayT: 0} }
function bgBlobs(s, c) {
  var g = c.createLinearGradient(0, 0, W, H); g.addColorStop(0, "#1b0b33"); g.addColorStop(1, "#07040d"); box(c, g, 0, 0, W, H)
  text(c, "RIVAL OS", W/2, 340, 110, "#3b1766")
  s.icons.forEach(function(i) { box(c, i.col, i.x, i.y, 66, 58); box(c, "#ffffff", i.x+10, i.y+12, 46, 6); box(c, "#ffffff", i.x+10, i.y+26, 30, 6); text(c, i.name, i.x+33, i.y+78, 15, "#e8d8ff") })
  box(c, "#140a24", 0, 690, W, 30); box(c, "#9d4edd", 0, 690, W, 3); for (var k = 0; k < 9; k++) box(c, "#4b1d7d", 420 + k*50, 696, 36, 20)
}
function crater(x, y, r) { return function(c) {
  dot(c, "rgba(157,78,221,0.5)", x, y, r+5); dot(c, "#000000", x, y, r)
  for (var i = 0; i < 7; i++) { var a = rnd(0, 7), px = x + Math.cos(a)*r, py = y + Math.sin(a)*r, pts = [px, py]
    for (var k = 0; k < 4; k++) { a += rnd(-0.6, 0.6); px += Math.cos(a)*rnd(8, 26); py += Math.sin(a)*rnd(8, 26); pts.push(px, py) }
    line(c, "#000000", 3, pts); line(c, "rgba(255,255,255,0.5)", 1, pts) } } }
function glass(x, y, len) { return function(c) {
  for (var i = 0; i < 9; i++) { var a = i*0.7 + rnd(-0.2, 0.2), px = x, py = y, pts = [x, y]
    for (var k = 0; k < 6; k++) { a += rnd(-0.25, 0.25); px += Math.cos(a)*len/6; py += Math.sin(a)*len/6; pts.push(px, py) }
    line(c, "rgba(220,240,255,0.7)", 1.6, pts) } } }
function explode(s, x, y, r) {
  s.boom.push({x: x, y: y, r: r, l: 0.45}); s.marks.push(crater(x, y, r*0.36)); sparks(s, x, y, "#ffb020", 14, 320)
  s.icons.forEach(function(i) { if (i.hp > 0 && Math.abs(i.x+33-x) < r+30 && Math.abs(i.y+30-y) < r+30) { i.hp--; sparks(s, i.x+33, i.y+30, i.col, 24, 280); s.marks.push(crater(i.x+rnd(0,66), i.y+rnd(0,58), i.hp ? 12 : 42)) } })
  s.b.forEach(function(b) { if (Math.abs(b.x-x) < r && Math.abs(b.y-y) < r) { b.vy = -420; b.vx = (b.x < x ? -1 : 1)*rnd(90, 200); b.say = pick(SAY); b.sayT = 1.2 } })
}
function stepBlobs(s, dt) {
  if (s.t > s.crack) { s.crack += Math.max(7, 30 - s.t/12); s.marks.push(glass(rnd(100, W-100), rnd(80, H-120), rnd(120, 200) + s.t)) }
  s.b.forEach(function(b, k) {
    b.vy += 800*dt; b.x += b.vx*dt; b.y += b.vy*dt; b.sayT -= dt; b.fire -= dt
    if (b.y > b.floor) { b.y = b.floor; b.vy = Math.random() < 0.03 ? -380 : 0; if (Math.abs(b.vx) > 80) b.vx *= 0.9 }
    if (b.x < 20 || b.x > W-20) { b.vx = -b.vx; b.x = Math.min(W-20, Math.max(20, b.x)) }
    if (Math.random() < 0.004) b.floor = pick([680, 560, 430, 330, 220])
    if (b.fire < 0) { b.fire = rnd(7, 15) - s.t/60; var v = pick(s.b)
      s.bombs.push({x: b.x, y: b.y-20, vx: (v.x-b.x)*0.9 + rnd(-80,80), vy: rnd(-520,-300), l: rnd(0.8,1.5)}); if (Math.random() < 0.4) { b.say = pick(SAY); b.sayT = 1.2 } }
  })
  for (var i = s.bombs.length-1; i >= 0; i--) { var m = s.bombs[i]; m.vy += 700*dt; m.x += m.vx*dt; m.y += m.vy*dt; m.l -= dt
    if (m.l <= 0 || m.y > 690) { s.bombs.splice(i, 1); explode(s, m.x, Math.min(690, m.y), rnd(40, 75)) } }
  for (var e = s.boom.length-1; e >= 0; e--) { s.boom[e].l -= dt; if (s.boom[e].l <= 0) s.boom.splice(e, 1) }
}
function drawBlobs(s, c) {
  s.b.forEach(function(b) {
    var col = b.team ? "#46ff7a" : "#ff4fd8", sq = 1 + Math.sin(s.t*9 + b.r)*0.08, r = b.r
    c.save(); c.translate(b.x, b.y - r); c.scale(2 - sq, sq)
    dot(c, col, 0, 0, r); box(c, col, -r, 0, 2*r, r*0.8)
    line(c, col, 4, [-6, -r+3, -12, -r-10]); dot(c, col, -12, -r-12, 4)
    var look = b.vx > 0 ? 3 : -3
    dot(c, "#fff", -7, -5, 8); dot(c, "#fff", 8, -6, 10); dot(c, "#000", -7+look, -5, 3.5); dot(c, "#000", 8+look, -5, 4.5)
    line(c, "#000", 3, [-8, 9, 0, 13 + Math.sin(s.t*6+r)*3, 9, 8]); c.restore()
    if (b.sayT > 0) { box(c, "#ffffff", b.x-48, b.y-2*r-44, 96, 24); text(c, b.say, b.x, b.y-2*r-27, 15, "#000000") }
  })
  s.bombs.forEach(function(m) { dot(c, "#111111", m.x, m.y, 9); dot(c, "#ffcc00", m.x+6, m.y-9, 3 + Math.sin(s.t*30)) })
  s.boom.forEach(function(e) { var k = 1 - e.l/0.45; dot(c, "rgba(255,140,0," + (1-k) + ")", e.x, e.y, e.r*(0.4+k)); dot(c, "rgba(255,255,210," + (1-k) + ")", e.x, e.y, e.r*k*0.7) })
}

// ---------------- 2. BASE WAR ----------------
var TEAM = ["#c77dff", "#46ff7a", "#ff5a4f", "#3fd8ff"], NAME = ["RIVAL", "TOXIN", "EMBER", "FROST"]
var SPOT = [[0,0],[95,10],[10,88],[118,92],[200,30]]
function makeBases(s) {
  s.base = []; for (var i = 0; i < 4; i++) s.base.push({i: i, x: i % 2 ? W-135 : 135, y: i < 2 ? 135 : H-125, b: [], build: rnd(0,2), make: rnd(3,6)})
  s.u = []; s.shot = []; s.boom = []
}
function bgBases(s, c) {
  box(c, "#2b2118", 0, 0, W, H)
  for (var i = 0; i < 900; i++) dot(c, pick(["#33281c","#241b13","#3a2d20","#1f1a14"]), rnd(0,W), rnd(0,H), rnd(2,22))
  for (var k = 0; k < 90; k++) { var x = W/2 + rnd(-130,130), y = H/2 + rnd(-90,90), h = rnd(8,24); poly(c, pick(["#2cff66","#12b84a","#8dffa8"]), [x-5,y, x,y-h, x+5,y]) }
}
function stepBases(s, dt) {
  s.base.forEach(function(a) {
    a.build -= dt; a.make -= dt
    if (a.build < 0 && a.b.length < 5) { a.build = 5; var n = 0; while (a.b.some(function(q) { return q.k === n })) n++
      var p = SPOT[n]; a.b.push({k: n, x: a.x + (a.i % 2 ? -p[0] : p[0]) - (a.i % 2 ? -40 : 40), y: a.y + (a.i < 2 ? p[1] : -p[1]) - (a.i < 2 ? 30 : -30), hp: 100, up: 0, cool: 1}) }
    a.b.forEach(function(q) { q.up = Math.min(1, q.up + dt/2.5)
      if (q.k === 4) { q.cool -= dt; if (q.cool < 0) { q.cool = 0.9; var t = near(s.u, q, a.i, 260); if (t) s.shot.push({x: q.x, y: q.y-26, tx: t.x, ty: t.y, l: 0.14, col: TEAM[a.i], hit: t, dmg: 18}) } } })
    var mine = 0; s.u.forEach(function(u) { if (u.team === a.i) mine++ })
    if (a.make < 0 && a.b.length > 1 && mine < 7) { a.make = rnd(2.5, 5); var foe; do { foe = Math.floor(rnd(0,4)) } while (foe === a.i)
      s.u.push({team: a.i, foe: foe, x: a.x, y: a.y, hp: 60 + rnd(0,30), a: 0, ta: 0, cool: rnd(0,1), big: Math.random() < 0.2}) }
  })
  s.u.forEach(function(u) {
    var t = near(s.u, u, u.team, 150), bt = null
    if (!t) { var f = s.base[u.foe]; bt = f.b.length ? f.b[0] : null }
    var goal = t || bt || s.base[u.foe], dx = goal.x - u.x, dy = goal.y - u.y, d = Math.sqrt(dx*dx+dy*dy) || 1
    u.ta = Math.atan2(dy, dx); u.cool -= dt
    if (d > 120) { u.a = Math.atan2(dy + Math.sin(s.t + u.hp)*40, dx); var v = u.big ? 30 : 52; u.x += Math.cos(u.a)*v*dt; u.y += Math.sin(u.a)*v*dt }
    else if (u.cool < 0) { if (!t && !bt) u.foe = (u.foe + 1) % 4; if (u.foe === u.team) u.foe = (u.foe + 1) % 4
      if (t || bt) { u.cool = u.big ? 1.6 : 1; s.shot.push({x: u.x+Math.cos(u.ta)*22, y: u.y+Math.sin(u.ta)*22, tx: goal.x, ty: goal.y - (bt ? 15 : 0), l: 0.12, col: u.big ? "#ffd23f" : TEAM[u.team], hit: goal, dmg: u.big ? 30 : 12}) } }
  })
  for (var i = s.shot.length-1; i >= 0; i--) { var h = s.shot[i]; h.l -= dt; if (h.l <= 0) { h.hit.hp -= h.dmg; sparks(s, h.tx, h.ty, "#ffcf6b", 5, 140); s.shot.splice(i,1) } }
  function die(x, y, r) { s.boom.push({x: x, y: y, r: r, l: 0.5}); sparks(s, x, y, "#ff8b20", 20, 250); s.marks.push(function(c) { dot(c, "rgba(0,0,0,0.55)", x, y, r*0.7); dot(c, "rgba(0,0,0,0.6)", x+rnd(-9,9), y+rnd(-9,9), r*0.4) }) }
  s.u = s.u.filter(function(u) { if (u.hp > 0) return true; die(u.x, u.y, u.big ? 38 : 26); return false })
  s.base.forEach(function(a) { a.b = a.b.filter(function(q) { if (q.hp > 0) return true; die(q.x, q.y, 55); return false }) })
  for (var e = s.boom.length-1; e >= 0; e--) { s.boom[e].l -= dt; if (s.boom[e].l <= 0) s.boom.splice(e,1) }
}
function near(list, o, team, range) { var best = null, bd = range*range; for (var i = 0; i < list.length; i++) { var u = list[i]; if (u.team === team) continue; var d = (u.x-o.x)*(u.x-o.x)+(u.y-o.y)*(u.y-o.y); if (d < bd) { bd = d; best = u } } return best }
function iso(c, x, y, w, d, h, top, l, r) {
  poly(c, l, [x-w, y, x, y+d, x, y+d-h, x-w, y-h]); poly(c, r, [x, y+d, x+w, y, x+w, y-h, x, y+d-h]); poly(c, top, [x-w, y-h, x, y-d-h, x+w, y-h, x, y+d-h]) }
function drawBases(s, c) {
  s.base.forEach(function(a) { var col = TEAM[a.i]
    a.b.forEach(function(q) {
      var h = [44, 24, 30, 36, 16][q.k]*q.up, w = [46, 26, 36, 36, 18][q.k]
      iso(c, q.x, q.y, w, w/2, h, "#8d8578", "#4f493f", "#6b6458")
      line(c, col, 3, [q.x-w, q.y-h*0.6, q.x, q.y+w/2-h*0.6, q.x+w, q.y-h*0.6])
      if (q.up < 1) line(c, "#ffd23f", 2, [q.x-w, q.y-h-14, q.x+w, q.y-h-14, q.x, q.y-h])
      else if (q.k === 0) { iso(c, q.x-8, q.y-h, 16, 8, 16, col, "#333", "#555"); line(c, "#222", 4, [q.x+14, q.y-h, q.x+14, q.y-h-26, q.x+14+Math.cos(s.t*2)*22, q.y-h-26]) }
      else if (q.k === 1) { dot(c, col, q.x, q.y-h-4, 9 + Math.sin(s.t*4)*2) }
      else if (q.k === 4) { dot(c, "#2a2a2a", q.x, q.y-h-8, 11); dot(c, col, q.x, q.y-h-10, 5) }
      else { box(c, "#222", q.x-9, q.y-h-2, 18, 8); line(c, col, 2, [q.x+w/2, q.y-h, q.x+w/2, q.y-h-20]); poly(c, col, [q.x+w/2, q.y-h-20, q.x+w/2+14, q.y-h-15+Math.sin(s.t*5)*2, q.x+w/2, q.y-h-10]) }
      if (q.hp < 100) { box(c, "#000", q.x-25, q.y-h-32, 50, 5); box(c, q.hp > 40 ? "#46ff7a" : "#ff3b30", q.x-25, q.y-h-32, q.hp/2, 5) }
    })
    text(c, NAME[a.i], a.x, a.i < 2 ? 24 : H-10, 16, col)
  })
  s.u.forEach(function(u) { var k = u.big ? 1.45 : 1, col = TEAM[u.team]
    c.save(); c.translate(u.x, u.y); c.scale(k, k*0.85)
    dot(c, "rgba(0,0,0,0.35)", 3, 6, 16)
    c.save(); c.rotate(u.a); box(c, "#1c1a17", -18, -15, 36, 8); box(c, "#1c1a17", -18, 7, 36, 8); box(c, "#77706a", -15, -10, 30, 20); box(c, col, -13, -7, 8, 14); c.restore()
    c.rotate(u.ta); dot(c, "#9a948a", 0, 0, 9); box(c, col, -5, -3, 8, 6); box(c, "#cfc8bd", 4, -2, 20, 4); if (u.big) box(c, "#cfc8bd", 4, 4, 18, 3)
    c.restore()
  })
  s.shot.forEach(function(h) { line(c, h.col, 3, [h.x, h.y, h.tx, h.ty]); dot(c, "#fff", h.x, h.y, 5) })
  s.boom.forEach(function(e) { var k = 1-e.l/0.5; dot(c, "rgba(255,120,0," + (1-k) + ")", e.x, e.y, e.r*(0.3+k)); dot(c, "rgba(255,240,160," + (1-k) + ")", e.x, e.y-k*14, e.r*0.5*(1-k*0.5)) })
}

// ---------------- 3. SABER PENGUIN ----------------
function makeRunner(s) {
  s.x = 0; s.y = 560; s.vy = 0; s.jumps = 0; s.flip = 0; s.slash = 0; s.coins = 0; s.kills = 0; s.foes = []; s.gold = []; s.halves = []; s.gaps = []; s.next = 700; s.coinAt = 400
}
function stepRunner(s, dt) {
  var v = 260 + Math.min(120, s.t/2); s.x += v*dt; s.slash -= dt
  if (s.x + W > s.next) { var at = s.next; if (Math.random() < 0.18) s.gaps.push({x: at, w: rnd(90,170)}); else s.foes.push({x: at, k: Math.floor(rnd(0,3)), fly: Math.random() < 0.25 ? rnd(70,150) : 0}); s.next += rnd(220,420) }
  if (s.x + W > s.coinAt) { var base = rnd(380,520); for (var i = 0; i < 6; i++) s.gold.push({x: s.coinAt + i*42, y: base - Math.sin(i/5*Math.PI)*70}); s.coinAt += rnd(420,700) }
  var px = s.x + 330, over = s.gaps.some(function(g) { return px > g.x && px < g.x+g.w })
  var soon = s.gaps.some(function(g) { return g.x - px > 0 && g.x - px < 55 })
  if (s.y >= 560 && !over && (soon || Math.random() < 0.006)) { s.vy = -620; s.jumps = 1 }
  else if (s.jumps === 1 && s.vy > -80 && (over || Math.random() < 0.05)) { s.vy = -560; s.jumps = 2; s.flip = 0.55; sparks(s, 330, s.y, "#c77dff", 10, 120) }
  s.vy += 1500*dt; s.y += s.vy*dt; s.flip = Math.max(0, s.flip - dt)
  if (s.y >= 560 && (!over || s.y > 640)) { s.y = 560; s.vy = 0; s.jumps = 0 }
  s.foes = s.foes.filter(function(f) {
    f.x -= 60*dt; var dx = f.x - px, fy = 560 - f.fly
    if (dx < 95 && dx > -40) {
      if (Math.abs(fy - s.y) > 90 && s.y >= 560 && f.fly) { s.vy = -640; s.jumps = 1; return true }
      s.slash = 0.22; s.kills++; sparks(s, f.x - s.x, fy-26, ["#ff5a4f","#46ff7a","#ffd23f"][f.k], 22, 300)
      s.halves.push({x: f.x - s.x, y: fy-26, k: f.k, vx: rnd(60,200), vy: -rnd(250,450), a: 0, d: -1}, {x: f.x - s.x, y: fy-26, k: f.k, vx: rnd(150,300), vy: -rnd(50,200), a: 0, d: 1}); return false }
    return dx > -500 })
  s.gold = s.gold.filter(function(g) { if (Math.abs(g.x - px) < 34 && Math.abs(g.y - (s.y-35)) < 90) { s.coins++; sparks(s, g.x - s.x, g.y, "#ffe566", 6, 110); return false } return g.x > s.x - 20 })
  s.halves = s.halves.filter(function(h) { h.x += (h.vx - v)*dt; h.y += h.vy*dt; h.vy += 900*dt; h.a += dt*9*h.d; return h.y < H+50 })
  s.gaps = s.gaps.filter(function(g) { return g.x + g.w > s.x - 50 })
}
function monster(c, k, half) {
  var col = ["#c2342b","#2f9e58","#b8891f"][k]
  c.beginPath(); c.fillStyle = col
  if (half) { c.arc(0, 0, 26, half < 0 ? Math.PI : 0, half < 0 ? 2*Math.PI : Math.PI); c.fill(); return }
  c.arc(0, 0, 26, 0, 7); c.fill(); poly(c, col, [-22,-14, -34,-40, -8,-24]); poly(c, col, [22,-14, 34,-40, 8,-24])
  dot(c, "#fff6c0", -10, -5, 6); dot(c, "#fff6c0", 7, -5, 6); dot(c, "#000", -12, -4, 3); dot(c, "#000", 5, -4, 3)
  poly(c, "#fff", [-14,9, -8,19, -3,9, 2,19, 8,9])
}
function drawRunner(s, c) {
  var g = c.createLinearGradient(0,0,0,H); g.addColorStop(0, "#12061f"); g.addColorStop(0.65, "#5a1a3e"); g.addColorStop(1, "#130710"); box(c, g, 0, 0, W, H)
  dot(c, "rgba(255,190,90,0.18)", 900, 220, 190); dot(c, "#ffcf7a", 900, 220, 130)
  for (var l = 0; l < 2; l++) { var sp = l ? 0.45 : 0.15, col = l ? "#1d0a22" : "#35123a"
    for (var i = -1; i < 9; i++) { var x = i*190 - (s.x*sp % 190), n = Math.abs(Math.floor(s.x*sp/190) + i), h = 140 + (n*73 % 170) + l*20
      box(c, col, x, 580-h+l*30, 120, h); poly(c, col, [x-22, 580-h+l*30, x+60, 535-h+l*30, x+142, 580-h+l*30]); box(c, l ? "#7b2cbf" : "#5b2474", x+52, 600-h+l*30, 14, 22) } }
  box(c, "#0d0612", 0, 580, W, 140); box(c, "#c77dff", 0, 578, W, 4)
  s.gaps.forEach(function(q) { box(c, "#000", q.x - s.x, 576, q.w, 144); box(c, "rgba(157,78,221,0.45)", q.x - s.x, 690, q.w, 30) })
  s.gold.forEach(function(q) { var w = Math.abs(Math.cos(s.t*5 + q.x/60))*12 + 2; c.save(); c.translate(q.x - s.x, q.y); c.scale(w/13, 1); dot(c, "#ffd23f", 0, 0, 13); dot(c, "#fff1a8", 0, 0, 7); c.restore() })
  s.foes.forEach(function(f) { c.save(); c.translate(f.x - s.x, 560 - f.fly - 26 + Math.sin(s.t*8 + f.x)*4); monster(c, f.k, 0); if (f.fly) { var w = Math.sin(s.t*20)*14; poly(c, "#ddd", [-24,0, -54,-14+w, -28,12]); poly(c, "#ddd", [24,0, 54,-14+w, 28,12]) } c.restore() })
  s.halves.forEach(function(h) { c.save(); c.translate(h.x, h.y); c.rotate(h.a); monster(c, h.k, h.d); line(c, "#e3b6ff", 3, [-26,0, 26,0]); c.restore() })
  c.save(); c.translate(330, s.y - 36)
  if (s.flip > 0) c.rotate(-(1 - s.flip/0.55)*Math.PI*2)
  var run = s.y >= 560 ? Math.sin(s.t*18)*9 : 0
  poly(c, "#b026ff", [-16,-14, -58 - Math.sin(s.t*14)*8, -4, -48, 12, -14,4])
  poly(c, "#ff9d1f", [-18+run,36, 4+run,36, -4+run,27]); poly(c, "#ff9d1f", [2-run,36, 24-run,36, 14-run,27])
  c.save(); c.scale(0.8,1); dot(c, "#10121c", 0, 2, 34); dot(c, "#f4f4ff", 8, 9, 24); c.restore()
  dot(c, "#10121c", 4, -30, 21); dot(c, "#fff", 12, -34, 7); dot(c, "#000", 14, -34, 3.5); poly(c, "#ff9d1f", [20,-30, 40,-25, 20,-20]); box(c, "#b026ff", -18, -44, 40, 7)
  var a = s.slash > 0 ? -2.1 + (1 - s.slash/0.22)*3.3 : -0.55 + Math.sin(s.t*6)*0.08
  if (s.slash > 0) { c.strokeStyle = "rgba(199,125,255,0.45)"; c.lineWidth = 34; c.beginPath(); c.arc(16, -2, 66, -2.1, a); c.stroke() }
  c.translate(16, -2); c.rotate(a); box(c, "#888", -6, -4, 18, 8); c.lineCap = "round"
  line(c, "rgba(176,38,255,0.35)", 20, [14,0, 90,0]); line(c, "#c04dff", 9, [14,0, 90,0]); line(c, "#ffffff", 3, [14,0, 90,0])
  c.restore()
  text(c, "COINS " + s.coins + "     SLAIN " + s.kills, 170, 44, 24, "#ffd23f"); text(c, "TUX : THE LAST SABER", W-180, 44, 20, "#e3b6ff")
}
