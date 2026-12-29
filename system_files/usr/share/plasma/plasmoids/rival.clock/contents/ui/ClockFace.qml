import QtQuick
Item {
  id: face
  property date now: new Date()
  implicitWidth: Math.max(time.implicitWidth, day.implicitWidth) + 18
  implicitHeight: 52
  Rectangle { anchors { fill: parent; topMargin: 2; bottomMargin: 2 } radius: 10; color: "#e6160d26"; border { color: "#9d4edd"; width: 1 } }
  Column {
    anchors.centerIn: parent
    spacing: -2
    Text { id: time; anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(face.now, "HH:mm")
      color: "#ffffff"; font { pixelSize: 24; weight: Font.Black } style: Text.Outline; styleColor: "#7b2cbf" }
    Text { id: day; anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(face.now, "ddd d MMM")
      color: "#e2c2ff"; font { pixelSize: 13; weight: Font.Bold } }
  }
  Timer { interval: 1000; running: true; repeat: true; onTriggered: face.now = new Date() }
}
