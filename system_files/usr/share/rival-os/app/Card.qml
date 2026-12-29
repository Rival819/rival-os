import QtQuick
import QtQuick.Layouts

Rectangle {
    default property alias content: col.data
    property string heading: ""
    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + 32
    radius: 14; color: "#171128"; border.color: "#33255a"
    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
        spacing: 10
        Text { visible: heading !== ""; text: heading; color: "#c78bff"; font.pixelSize: 18; font.bold: true }
    }
}
