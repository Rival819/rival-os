import QtQuick
import QtQuick.Controls.Basic

Button {
    id: b
    property bool strong: false
    implicitHeight: 40
    leftPadding: 18; rightPadding: 18
    font.pixelSize: 15; font.bold: true
    contentItem: Text {
        text: b.text; font: b.font; color: b.enabled ? "white" : "#7d7394"
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }
    background: Rectangle {
        radius: 9
        color: !b.enabled ? "#1d1730" : b.strong ? (b.down ? "#6d1fc4" : b.hovered ? "#a44bff" : "#8b2be8")
                                                  : (b.down ? "#221a3a" : b.hovered ? "#3a2b61" : "#2b2048")
        border.color: b.visualFocus ? "#d7a8ff" : "#4a3578"
    }
}
