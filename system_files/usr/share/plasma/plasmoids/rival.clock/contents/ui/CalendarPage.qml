import QtQuick
import QtQuick.Controls.Basic as C
Rectangle {
  id: cal
  property date shown: new Date()
  implicitWidth: 320; implicitHeight: 300
  color: "#f20e0a16"; radius: 14; border { color: "#9d4edd"; width: 2 }
  function step(n) { shown = new Date(shown.getFullYear(), shown.getMonth() + n, 1) }
  component Arrow: Text { property int by; color: "#d68cff"; font { pixelSize: 24; weight: Font.Black }
    MouseArea { anchors { fill: parent; margins: -10 } onClicked: cal.step(parent.by) } }
  Arrow { text: "‹"; by: -1; x: 22; y: 10 }
  Arrow { text: "›"; by: 1; anchors.right: parent.right; anchors.rightMargin: 22; y: 10 }
  Text { anchors.horizontalCenter: parent.horizontalCenter; y: 14; text: Qt.formatDate(cal.shown, "MMMM yyyy"); color: "white"; font { pixelSize: 18; weight: Font.Bold } }
  C.DayOfWeekRow { id: week; anchors { top: parent.top; topMargin: 52; left: parent.left; right: parent.right; margins: 12 }
    delegate: Text { required property var model; text: model.shortName; color: "#c77dff"; horizontalAlignment: Text.AlignHCenter; font { pixelSize: 13; weight: Font.Bold } } }
  C.MonthGrid {
    anchors { top: week.bottom; topMargin: 8; left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 }
    month: cal.shown.getMonth(); year: cal.shown.getFullYear()
    delegate: Rectangle {
      required property var model
      radius: 8; color: model.today ? "#7b2cbf" : "transparent"
      Text { anchors.centerIn: parent; text: parent.model.day; color: parent.model.month === cal.shown.getMonth() ? "white" : "#6a5a80"; font { pixelSize: 14; weight: Font.DemiBold } }
    }
  }
}
