import QtQuick
import QtQuick.Controls.Basic

TextField {
    color: "white"; font.pixelSize: 15
    placeholderTextColor: "#8d81aa"; selectionColor: "#8b2be8"
    implicitHeight: 40; leftPadding: 12
    background: Rectangle { radius: 9; color: "#0f0b1c"; border.color: parent.activeFocus ? "#a44bff" : "#3a2b61" }
}
