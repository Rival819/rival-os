import QtQuick
// A real cube (prism) in perspective. pos = which face is in front (fractions = turning).
Item {
  id: cube
  property int count: 4
  property real pos: 0
  property Component face
  readonly property real step: 360 / Math.max(count, 4)
  readonly property real radius: (width / 2) / Math.tan(step * Math.PI / 360)
  readonly property real back: Math.abs(Math.sin(Math.PI * (pos - Math.floor(pos)))) * width * 0.45
  Repeater {
    model: cube.count
    Item {
      id: f
      required property int index
      width: cube.width; height: cube.height
      readonly property real turns: { let d = (index - cube.pos) % cube.count; if (d > cube.count/2) d -= cube.count; if (d < -cube.count/2) d += cube.count; return d }
      readonly property real angle: turns * cube.step
      visible: Math.cos(angle * Math.PI / 180) > cube.radius / (cube.width * 2 + cube.radius + cube.back) - 0.001
      z: Math.cos(angle * Math.PI / 180)
      transform: Matrix4x4 {
        matrix: {
          const w = cube.width, h = cube.height, d = w * 2
          const m = Qt.matrix4x4()
          m.translate(Qt.vector3d(w/2, h/2, 0))
          m.scale(Qt.vector3d(1, 1, 0))
          const p = Qt.matrix4x4(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,-1/d,1)
          const r = Qt.matrix4x4(); r.translate(Qt.vector3d(0, 0, -cube.radius - cube.back)); r.rotate(f.angle, Qt.vector3d(0, 1, 0))
          r.translate(Qt.vector3d(0, 0, cube.radius)); r.translate(Qt.vector3d(-w/2, -h/2, 0))
          return m.times(p).times(r)
        }
      }
      Loader { anchors.fill: parent; sourceComponent: cube.face; property int faceIndex: f.index }
      Rectangle { anchors.fill: parent; color: "black"; opacity: Math.min(0.55, Math.abs(f.turns) * 0.55) }
    }
  }
}
