import QtQuick
import "cube.js" as C
// A real 3D box in perspective. q = orientation, m = 0 flat full screen .. 1 cube, back = pulled away.
Item {
  id: cube
  property int count: 6
  property var q: [1, 0, 0, 0]
  property real m: 0
  property real back: 0
  property Component face
  readonly property var rm: C.rot(q)
  Repeater {
    model: Math.min(6, cube.count)
    Item {
      id: f
      required property int index
      width: cube.width; height: cube.height
      readonly property real edge: cube.height * 0.82
      readonly property real half: cube.m * edge / 2
      readonly property var n: C.apply(cube.rm, C.N[index])
      readonly property real depth: -half - cube.back
      visible: n[0]*(-n[0]*half) + n[1]*(-n[1]*half) + n[2]*(cube.width*2 - (n[2]*half + depth)) > 0.001
      z: n[2]
      transform: Matrix4x4 {
        matrix: {
          const w = cube.width, h = cube.height, d = w * 2
          const sx = 1 + cube.m * (f.edge / w - 1), sy = 1 + cube.m * (f.edge / h - 1)
          const r = C.right(f.index), dn = C.D[f.index], nn = C.N[f.index], R = cube.rm
          const flat = Qt.matrix4x4(1,0,0,w/2, 0,1,0,h/2, 0,0,0,0, 0,0,0,1)
          const persp = Qt.matrix4x4(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,-1/d,1)
          const away = Qt.matrix4x4(1,0,0,0, 0,1,0,0, 0,0,1,f.depth, 0,0,0,1)
          const turn = Qt.matrix4x4(R[0][0],R[0][1],R[0][2],0, R[1][0],R[1][1],R[1][2],0, R[2][0],R[2][1],R[2][2],0, 0,0,0,1)
          const place = Qt.matrix4x4(r[0],dn[0],nn[0],nn[0]*f.half, r[1],dn[1],nn[1],nn[1]*f.half, r[2],dn[2],nn[2],nn[2]*f.half, 0,0,0,1)
          const fit = Qt.matrix4x4(sx,0,0,-w/2*sx, 0,sy,0,-h/2*sy, 0,0,1,0, 0,0,0,1)
          return flat.times(persp).times(away).times(turn).times(place).times(fit)
        }
      }
      Loader { anchors.fill: parent; sourceComponent: cube.face; property int faceIndex: f.index }
      Rectangle { anchors.fill: parent; color: "black"; opacity: cube.m * Math.min(0.55, (1 - Math.max(0, f.n[2])) * 0.7)
        border.color: "#c77dff"; border.width: cube.m > 0.3 ? 4 : 0 }
    }
  }
}
