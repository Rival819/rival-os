.pragma library
// Six desktops on a box. 0-3 = the sides (front,right,back,left), 4 = top, 5 = bottom.
// x right, y down, z towards you. Each face: normal n and "down" direction d.
var N = [[0,0,1],[1,0,0],[0,0,-1],[-1,0,0],[0,-1,0],[0,1,0]]
var D = [[0,1,0],[0,1,0],[0,1,0],[0,1,0],[0,0,1],[0,0,-1]]
function cross(a, b) { return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]] }
function right(k) { return cross(D[k], N[k]) }
function mul(a, b) { return [a[0]*b[0]-a[1]*b[1]-a[2]*b[2]-a[3]*b[3], a[0]*b[1]+a[1]*b[0]+a[2]*b[3]-a[3]*b[2],
  a[0]*b[2]-a[1]*b[3]+a[2]*b[0]+a[3]*b[1], a[0]*b[3]+a[1]*b[2]-a[2]*b[1]+a[3]*b[0]] }
function axis(x, y, z, a) { var s = Math.sin(a/2); return [Math.cos(a/2), x*s, y*s, z*s] }
function rot(q) { var w=q[0], x=q[1], y=q[2], z=q[3]
  return [[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]] }
function apply(m, v) { return [0,1,2].map(function(i) { return m[i][0]*v[0]+m[i][1]*v[1]+m[i][2]*v[2] }) }
// the orientation that shows face k upright and facing you
function facing(k) {
  var m = [right(k), D[k], N[k]], t = m[0][0]+m[1][1]+m[2][2], q
  if (t > 0) { var s = Math.sqrt(t+1)*2; q = [s/4, (m[2][1]-m[1][2])/s, (m[0][2]-m[2][0])/s, (m[1][0]-m[0][1])/s] }
  else { var i = m[1][1] > m[0][0] ? 1 : 0; if (m[2][2] > m[i][i]) i = 2; var j = (i+1)%3, l = (i+2)%3
    var r = Math.sqrt(m[i][i]-m[j][j]-m[l][l]+1)*2; q = [(m[l][j]-m[j][l])/r, 0, 0, 0]; q[i+1] = r/4; q[j+1] = (m[j][i]+m[i][j])/r; q[l+1] = (m[l][i]+m[i][l])/r }
  return q
}
function slerp(a, b, t) {
  var d = a[0]*b[0]+a[1]*b[1]+a[2]*b[2]+a[3]*b[3]
  if (d < 0) { b = [-b[0],-b[1],-b[2],-b[3]]; d = -d }
  var p, q
  if (d > 0.9995) { p = 1-t; q = t } else { var th = Math.acos(d), s = Math.sin(th); p = Math.sin((1-t)*th)/s; q = Math.sin(t*th)/s }
  var o = [0,1,2,3].map(function(i) { return a[i]*p + b[i]*q }), n = Math.hypot(o[0],o[1],o[2],o[3])
  return o.map(function(v) { return v/n })
}
function front(q, count) { var m = rot(q), best = 0, z = -9; for (var k = 0; k < Math.min(6, count); k++) { var v = apply(m, N[k])[2]; if (v > z) { z = v; best = k } } return best }
function drag(q, dx, dy) { return mul(axis(1,0,0,-dy), mul(axis(0,1,0,dx), q)) }
function ease(t) { t = Math.max(0, Math.min(1, t)); return t*t*(3-2*t) }
