import QtQuick
import QtQuick.Window
Window {
  visible: true; width: 860; height: 560; color: "#0e0a16"; title: "Rival OS Setup"
  property string log: ""
  property int pct: 0
  Timer {
    interval: 800; running: true; repeat: true; triggeredOnStart: true
    onTriggered: {
      const x = new XMLHttpRequest()
      x.open("GET", "file://" + Qt.application.arguments[Qt.application.arguments.length-1])
      x.onreadystatechange = () => { if (x.readyState === 4) {
        const m = x.responseText.match(/@@\d+/g); if (m) pct = +m[m.length-1].slice(2)
        log = x.responseText.replace(/@@\d+\n/g, "") } }
      x.send()
    }
  }
  Image { x: 12; y: 4; height: 70; fillMode: Image.PreserveAspectFit; source: "file:///usr/share/rival-os/art/title.png" }
  Text { id: h; anchors.right: parent.right; anchors.rightMargin: 24; y: 44; text: pct + "%"; color: "#00ff41"; font.pixelSize: 26; font.bold: true }
  Rectangle { id: bar; x: 24; anchors.top: h.bottom; anchors.topMargin: 12; width: parent.width-48; height: 14; radius: 7; color: "#24163a"
    Rectangle { width: parent.width*pct/100; height: 14; radius: 7; color: "#00ff41"; Behavior on width { NumberAnimation { duration: 600 } } } }
  Flickable { x: 24; anchors.top: bar.bottom; anchors.topMargin: 16; width: parent.width-48; height: parent.height-y-40; clip: true
    contentHeight: t.height; contentY: Math.max(0, t.height-height)
    Text { id: t; width: parent.width; text: log; color: "#00ff41"; font.family: "monospace"; wrapMode: Text.Wrap } }
  Text { anchors { right: parent.right; bottom: parent.bottom; margins: 12 } text: "RivalScriptz"; color: "#c77dff"; font.bold: true }
}
