import QtQuick
Item {
  id: hole
  property real t: 0
  NumberAnimation on t { from: 0; to: 1; duration: 6000; loops: Animation.Infinite; running: hole.visible }
  Repeater { model: 6
    Rectangle { required property int index
      readonly property real k: (index / 6 + 1 - (hole.t * 3 % 1) / 6) 
      anchors.centerIn: parent; width: hole.width * 0.9 * k; height: width * 0.62; radius: height / 2
      color: "transparent"; border.color: "#9d4edd"; border.width: 2; opacity: Math.max(0, 0.5 - k * 0.35); rotation: k * 70 + hole.t * 360 } }
  Repeater { model: 110
    Rectangle { required property int index
      readonly property real k: 1 - ((index * 0.618 + hole.t * (2 + index % 3)) % 1)
      readonly property real a: index * 2.4 + (1 - k) * 7 + hole.t * 6.283
      width: 2 + k * 4; height: width; radius: width / 2; color: index % 4 ? "#c77dff" : "#ffffff"; opacity: k
      x: hole.width / 2 + Math.cos(a) * k * hole.width * 0.6; y: hole.height / 2 + Math.sin(a) * k * hole.height * 0.6 } }
}
