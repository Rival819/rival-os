import QtQuick
Item {
  id: b
  property bool hovered: false
  signal clicked()
  function pulse() { swallow.restart() }
  implicitWidth: 58; implicitHeight: 54
  Rectangle {
    id: tile
    anchors.centerIn: parent; width: 52; height: 48; radius: 12
    gradient: Gradient { GradientStop { position: 0; color: "#3a1464" } GradientStop { position: 1; color: "#12081f" } }
    border { color: b.hovered ? "#e0aaff" : "#9d4edd"; width: 2 }
    scale: b.hovered ? 1.1 : 1; Behavior on scale { NumberAnimation { duration: 120 } }
    Text { anchors.centerIn: parent; text: "Apps"; color: "#f1dcff"; font { pixelSize: 17; weight: Font.Black } style: Text.Outline; styleColor: "#7b2cbf" }
  }
  SequentialAnimation { id: swallow
    NumberAnimation { target: tile; property: "scale"; to: 1.3; duration: 130; easing.type: Easing.OutQuad }
    NumberAnimation { target: tile; property: "scale"; to: 1; duration: 350; easing.type: Easing.OutElastic } }
  MouseArea { anchors.fill: parent; hoverEnabled: true; onContainsMouseChanged: b.hovered = containsMouse; onClicked: b.clicked() }
}
