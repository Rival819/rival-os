import QtQuick
import org.kde.kwin as KWin

KWin.SceneEffect {
  id: effect
  property real pos: 0
  property bool manual: false
  property int last: -1

  function current() { return KWin.Workspace.desktops.indexOf(KWin.Workspace.currentDesktop) }
  function turnTo(target) {
    const n = KWin.Workspace.desktops.length
    let d = (target - effect.pos) % n
    if (d > n/2) d -= n
    if (d < -n/2) d += n
    spin.from = effect.pos; spin.to = effect.pos + d; spin.restart()
  }
  function open() {
    if (effect.visible) { land(current()); return }
    effect.manual = true; effect.pos = current(); effect.visible = true
  }
  function land(i) {
    const n = KWin.Workspace.desktops.length
    const k = ((i % n) + n) % n
    effect.manual = false
    effect.last = k
    KWin.Workspace.currentDesktop = KWin.Workspace.desktops[k]
    turnTo(k)
  }
  Component.onCompleted: effect.last = current()

  data: [
    NumberAnimation { id: spin; target: effect; property: "pos"; duration: 700; easing.type: Easing.InOutCubic
      onFinished: if (!effect.manual) effect.visible = false },
    Connections {
      target: KWin.Workspace
      function onCurrentDesktopChanged() {
        const now = effect.current()
        if (now === effect.last) return
        const from = effect.last
        effect.last = now
        if (effect.manual || from < 0) return
        if (!effect.visible) { effect.pos = from; effect.visible = true }
        effect.turnTo(now)
      }
    },
    KWin.ShortcutHandler { name: "RivalCube"; text: "Rival Cube: grab and turn"; sequence: "Meta+C"; onActivated: effect.open() }
  ]

  delegate: Rectangle {
    id: view
    color: "#06030d"
    focus: true
    Keys.onEscapePressed: effect.land(effect.current())
    Keys.onReturnPressed: effect.land(Math.round(effect.pos))
    Keys.onLeftPressed: effect.pos -= 0.25
    Keys.onRightPressed: effect.pos += 0.25
    Cube {
      anchors.fill: parent
      count: KWin.Workspace.desktops.length
      pos: effect.pos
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
            text: side.desk ? side.desk.name : ""; color: "#d68cff"; font.pixelSize: 36; font.bold: true; style: Text.Outline; styleColor: "black" }
        }
      }
    }
    MouseArea {
      anchors.fill: parent
      enabled: effect.manual
      property real startX
      property real startPos
      cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      onPressed: m => { startX = m.x; startPos = effect.pos }
      onPositionChanged: m => { if (pressed) effect.pos = startPos - (m.x - startX) / (width * 0.45) }
      onReleased: m => effect.land(m.button === Qt.RightButton ? effect.current() : Math.round(effect.pos))
    }
    Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 24 } visible: effect.manual
      text: "HOLD left mouse and drag to turn  -  release to land  -  Esc to cancel"; color: "white"; font.pixelSize: 20 }
  }
}
