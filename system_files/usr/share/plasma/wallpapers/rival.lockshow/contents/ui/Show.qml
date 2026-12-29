// Three 5-minute shows that loop: blob war, base war, penguin runner. Drawn in scenes.js
import QtQuick
import "scenes.js" as S
Rectangle {
  id: root
  color: "black"; clip: true
  property int first: Math.floor(Math.random() * 3)
  property var st: null
  property int scene: first
  function begin(i) { scene = i % 3; st = S.make(scene); layer.fresh = true; layer.requestPaint() }
  Component.onCompleted: begin(first)
  Item {
    width: 1280; height: 720
    transform: Scale { xScale: root.width / 1280; yScale: root.height / 720 }
    Canvas { id: layer; anchors.fill: parent; property bool fresh: true
      onPaint: { if (!root.st) return; const c = getContext("2d"); if (fresh) { c.reset(); S.background(root.st, c); fresh = false } S.damage(root.st, c) } }
    Canvas { id: top; anchors.fill: parent
      onPaint: { if (!root.st) return; const c = getContext("2d"); c.reset(); S.frame(root.st, c) } }
  }
  Timer { interval: 40; running: true; repeat: true
    onTriggered: { if (!root.st) return; S.step(root.st, 0.04); if (root.st.t > 300) root.begin(root.scene + 1); if (root.st.marks.length) layer.requestPaint(); top.requestPaint() } }
}
