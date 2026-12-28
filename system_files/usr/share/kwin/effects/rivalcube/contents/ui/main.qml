import QtQuick
import org.kde.kwin as KWin
import "cube.js" as C

KWin.SceneEffect {
  id: effect
  property var q: [1, 0, 0, 0]
  property var q0: [1, 0, 0, 0]
  property var q1: [1, 0, 0, 0]
  property real m: 0
  property real m0: 0
  property real pull: 0      // how far the black hole drags the cube back (in screen widths)
  property real pull0: 0
  property real p: 0
  property bool manual: false
  property bool turning: false
  property int last: -1

  function count() { return Math.min(6, KWin.Workspace.desktops.length) }
  function current() { return Math.max(0, Math.min(5, KWin.Workspace.desktops.indexOf(KWin.Workspace.currentDesktop))) }
  function turnTo(k) { q0 = q.slice(); q1 = C.facing(k); m0 = m; pull0 = pull; turning = true; spin.restart() }
  function open() {
    if (visible) { land(C.front(q, count())); return }
    spin.stop(); turning = false
    manual = true; q = C.facing(current()); m = 0; pull = 0; visible = true; suck.restart()
  }
  function land(k) {
    suck.stop(); manual = false; last = k
    KWin.Workspace.currentDesktop = KWin.Workspace.desktops[k]
    turnTo(k)
  }
  function shove(dx, dy) { if (manual) q = C.drag(q, dx, dy) }
  onPChanged: {
    if (!turning) return
    q = C.slerp(q0, q1, C.ease((p - 0.12) / 0.68))       // turns until the chosen face is upright
    const up = C.ease(p / 0.25), down = C.ease((p - 0.68) / 0.32)   // then flies out of the hole
    m = (m0 + (1 - m0) * up) * (1 - down)
    pull = (pull0 + (0.35 - pull0) * up) * (1 - down)
  }
  Component.onCompleted: last = current()

  data: [
    NumberAnimation { id: spin; target: effect; property: "p"; from: 0; to: 1; duration: 1500
      onFinished: if (!effect.manual) { effect.visible = false; effect.turning = false } },
    ParallelAnimation { id: suck
      NumberAnimation { target: effect; property: "m"; to: 1; duration: 500; easing.type: Easing.OutCubic }
      NumberAnimation { target: effect; property: "pull"; to: 1.1; duration: 900; easing.type: Easing.InOutCubic } },
    Connections {
      target: KWin.Workspace
      function onCurrentDesktopChanged() {
        const now = effect.current()
        if (now === effect.last) return
        const from = effect.last
        effect.last = now
        if (effect.manual || from < 0) return
        if (!effect.visible) { effect.q = C.facing(from); effect.m = 0; effect.pull = 0; effect.visible = true }
        effect.turnTo(now)
      }
    },
    KWin.ShortcutHandler { name: "RivalCube"; text: "Rival Cube: grab and turn"; sequence: "Meta+C"; onActivated: effect.open() }
  ]

  delegate: Rectangle {
    id: view
    color: "#030108"
    focus: true
    Keys.onEscapePressed: effect.land(effect.current())
    Keys.onReturnPressed: effect.land(C.front(effect.q, effect.count()))
    Keys.onLeftPressed: effect.shove(-Math.PI/2, 0)
    Keys.onRightPressed: effect.shove(Math.PI/2, 0)
    Keys.onUpPressed: effect.shove(0, -Math.PI/2)
    Keys.onDownPressed: effect.shove(0, Math.PI/2)
    BlackHole { anchors.fill: parent; opacity: Math.min(1, effect.pull * 1.6) }
    Cube {
      anchors.fill: parent
      count: effect.count()
      q: effect.q; m: effect.m; back: effect.pull * width
      face: Component {
        Item {
          id: side
          readonly property var desk: KWin.Workspace.desktops[parent.faceIndex]
          KWin.DesktopBackground { anchors.fill: parent; activity: KWin.Workspace.currentActivity; desktop: side.desk; output: view.KWin.SceneView.screen }
          Repeater {
            model: KWin.WindowFilterModel {
              activity: KWin.Workspace.currentActivity
              desktop: side.desk
              screenName: view.KWin.SceneView.screen.name
              windowModel: KWin.WindowModel {}
              minimizedWindows: false
              windowType: ~KWin.WindowFilterModel.Desktop
            }
            KWin.WindowThumbnail {
              required property var window
              wId: window.internalId
              x: window.x - view.KWin.SceneView.screen.geometry.x
              y: window.y - view.KWin.SceneView.screen.geometry.y
              width: window.width; height: window.height
              z: window.stackingOrder
            }
          }
          Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 30 } visible: effect.manual
            text: side.desk ? side.desk.name : ""; color: "#d68cff"; font.pixelSize: 44; font.bold: true; style: Text.Outline; styleColor: "black" }
        }
      }
    }
    MouseArea {
      anchors.fill: parent
      enabled: effect.manual
      property point from
      cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      onPressed: e => from = Qt.point(e.x, e.y)
      onPositionChanged: e => { if (pressed) { effect.shove((e.x - from.x) / (width * 0.22), (e.y - from.y) / (height * 0.35)); from = Qt.point(e.x, e.y) } }
      onReleased: e => effect.land(e.button === Qt.RightButton ? effect.current() : C.front(effect.q, effect.count()))
    }
    Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 24 } visible: effect.manual
      text: "HOLD left mouse and drag in any direction  -  release to land  -  arrows + Enter  -  Esc cancels"; color: "white"; font.pixelSize: 20 }
  }
}
