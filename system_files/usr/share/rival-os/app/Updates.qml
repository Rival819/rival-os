import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ApplicationWindow {
    id: win
    visible: true; width: 760; height: 700; minimumWidth: 560; minimumHeight: 480
    title: "Rival OS Updates"; color: "#0d0918"
    property string note: ""
    property bool noteBad: false
    Component.onCompleted: app.check()
    Connections {
        target: app
        function onMessage(text, bad) { win.note = text; win.noteBad = bad }
        function onLogLine(line) { log.append(line) }
    }

    ColumnLayout {
        anchors.fill: parent; anchors.margins: 20; spacing: 14

        Text { text: "Rival OS Updates"; color: "white"; font.pixelSize: 28; font.bold: true }

        Card {
            Text {
                Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "white"; font.pixelSize: 20; font.bold: true
                text: app.busy !== "" ? app.busy
                    : app.state === "new" ? "A new update is ready"
                    : app.state === "current" ? "You are up to date"
                    : app.state === "restart" ? "Restart to finish"
                    : app.state === "offline" ? "Could not check for updates" : "Checking..."
            }
            Text {
                Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "#b6a9d6"; font.pixelSize: 14
                text: app.state === "new" ? "Read what is new below. You choose if and when to install it."
                    : "Security and Bazzite updates install by themselves. New Rival OS features are your choice."
            }
            Text {
                Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "#ffd479"; font.pixelSize: 14; visible: app.old
                text: "Your Rival OS version is old and no longer gets security updates. Please update."
            }
            ProgressBar { Layout.fillWidth: true; indeterminate: true; visible: app.busy !== "" }
            RowLayout {
                spacing: 10
                Btn { text: "Update now"; strong: true; visible: app.state === "new"; enabled: app.busy === ""; onClicked: app.update() }
                Btn { text: "Restart now"; strong: true; visible: app.state === "restart"; enabled: app.busy === ""; onClicked: app.restart() }
                Btn { text: "Check again"; enabled: app.busy === ""; onClicked: { win.note = ""; app.check() } }
                Item { Layout.fillWidth: true }
                Btn { text: "Go back to previous version"; enabled: app.busy === ""; onClicked: backAsk.open() }
            }
            Text { Layout.fillWidth: true; visible: win.note !== ""; text: win.note; wrapMode: Text.WordWrap
                   color: win.noteBad ? "#ff8096" : "#7dffb0"; font.pixelSize: 14 }
        }

        Text { text: "What's new"; color: "#c78bff"; font.pixelSize: 18; font.bold: true }

        ListView {
            id: list
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 10
            model: app.releases
            ScrollBar.vertical: ScrollBar {}
            delegate: Rectangle {
                required property var modelData
                width: list.width - 12; height: c.implicitHeight + 24; radius: 12
                color: "#171128"; border.color: modelData.isNew ? "#a44bff" : "#33255a"
                ColumnLayout {
                    id: c
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                    Text {
                        Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "white"; font.pixelSize: 16; font.bold: true
                        textFormat: Text.PlainText
                        text: (modelData.isNew ? "NEW  " : modelData.isMine ? "INSTALLED  " : "") + modelData.title
                    }
                    Text { text: modelData.date; color: "#8d81aa"; font.pixelSize: 12 }
                    Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "#d8d0ee"; font.pixelSize: 14
                           textFormat: Text.PlainText; text: modelData.notes }
                }
            }
            Text { anchors.centerIn: parent; visible: list.count === 0 && app.busy === ""; color: "#8d81aa"; text: "No updates have been published yet." }
        }

        ScrollView {
            Layout.fillWidth: true; Layout.preferredHeight: 110; visible: log.text !== ""
            TextArea { id: log; readOnly: true; color: "#7dffb0"; font.family: "monospace"; font.pixelSize: 11
                       background: Rectangle { color: "#05030a"; radius: 8 } }
        }
    }

    Dialog {
        id: backAsk
        anchors.centerIn: parent; modal: true; width: 420
        background: Rectangle { color: "#1d1535"; radius: 14; border.color: "#8b2be8" }
        contentItem: ColumnLayout {
            spacing: 14
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "white"; font.pixelSize: 15
                   text: "Go back to the version you had before the last update? It takes effect after a restart." }
            RowLayout {
                Item { Layout.fillWidth: true }
                Btn { text: "Cancel"; onClicked: backAsk.close() }
                Btn { text: "Go back"; strong: true; onClicked: { backAsk.close(); app.goBack() } }
            }
        }
    }
}
