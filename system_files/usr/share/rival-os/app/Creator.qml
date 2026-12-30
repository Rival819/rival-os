import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: win
    visible: true; width: 800; height: 780; minimumWidth: 640; minimumHeight: 520
    title: "Creator Control"; color: "#0d0918"
    property string note: ""
    property bool noteBad: false
    property bool idle: app.busy === ""
    property string picked: ""
    // the newest change is selected until you click another one
    readonly property var chosen: app.history.find(c => c.id === picked) || app.history[0] || null
    Connections {
        target: app
        function onMessage(text, bad) { win.note = text; win.noteBad = bad }
        function onLogLine(line) { log.append(line) }
        function onChanged() { if (!app.unlocked && app.busy === "") { pwIn.forceActiveFocus() } }
    }

    function confirm(question, yesText, action) {
        ask.question = question; ask.yesText = yesText; ask.action = action; ask.open()
    }

    // ------------------------------------------------ locked screen
    ColumnLayout {
        anchors.centerIn: parent; width: 420; spacing: 12
        visible: !app.unlocked
        Text { text: "CREATOR"; color: "#c78bff"; font.pixelSize: 34; font.bold: true; Layout.alignment: Qt.AlignHCenter }
        Field {
            id: pwIn
            Layout.fillWidth: true; focus: true; placeholderText: "Creator password"
            echoMode: showIn.checked ? TextInput.Normal : TextInput.Password
            onAccepted: { win.note = ""; app.unlock(text) }
        }
        Check { id: showIn; text: "Show password" }
        Btn { text: "Unlock"; strong: true; Layout.fillWidth: true; enabled: win.idle && pwIn.text !== ""; onClicked: { win.note = ""; app.unlock(pwIn.text) } }
        Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
               text: app.busy !== "" ? app.busy : win.note; color: win.noteBad ? "#ff8096" : "#b6a9d6" }
    }

    // ------------------------------------------------ control screen
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 16; spacing: 10
        visible: app.unlocked
        onVisibleChanged: if (visible) pwIn.text = ""

        RowLayout {
            Text { text: "Creator Control"; color: "white"; font.pixelSize: 26; font.bold: true; Layout.fillWidth: true }
            Btn { text: "Manual"; enabled: win.idle; onClicked: app.manual() }
            Btn { text: "Change password"; enabled: win.idle; onClicked: pwDialog.open() }
            Btn { text: "Lock"; enabled: win.idle; onClicked: { win.note = ""; app.lock() } }
        }
        Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; font.pixelSize: 14; font.bold: true
               visible: text !== ""; text: app.busy !== "" ? app.busy : win.note
               color: app.busy !== "" ? "#ffd479" : win.noteBad ? "#ff8096" : "#7dffb0" }
        ProgressBar { Layout.fillWidth: true; indeterminate: true; visible: !win.idle }

        ScrollView {
            id: scroll
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; contentWidth: availableWidth
            ColumnLayout {
                width: scroll.availableWidth - 8; spacing: 12

                Card {
                    heading: "1.  Try a change"
                    Hint { text: "Load the file Claude gave you, then press Test. Only this PC changes." }
                    RowLayout {
                        Btn { text: "Load change"; strong: true; enabled: win.idle; onClicked: picker.open() }
                        Btn { text: "Test"; strong: true; enabled: win.idle && app.files.length > 0
                              onClicked: win.confirm("Run this change on this PC with administrator rights? Only test files you trust.", "Test it", function() { app.test() }) }
                        Btn { text: "Clear"; enabled: win.idle && app.files.length > 0; onClicked: app.clear() }
                    }
                    Text { Layout.fillWidth: true; wrapMode: Text.WrapAnywhere; color: "white"; font.pixelSize: 13
                           textFormat: Text.PlainText
                           text: app.files.length === 0 ? "Nothing loaded." : "Loaded:\n" + app.files.join("\n") }
                    Hint { visible: app.later.length > 0; color: "#ffd479"
                           text: "These parts only show on a new ISO, so Test cannot preview them:\n" + app.later.join("\n") }
                    Text { text: "Tested changes on this PC"; color: "#c78bff"; font.pixelSize: 15; font.bold: true }
                    Hint { visible: app.history.length === 0; text: "Nothing to revert." }
                    Repeater {
                        model: app.history
                        RadioButton {
                            id: row
                            required property var modelData
                            text: modelData.name + "   (" + modelData.date + ")"
                            checked: win.chosen !== null && win.chosen.id === modelData.id
                            onClicked: win.picked = modelData.id
                            contentItem: Text { leftPadding: row.indicator.width + 8; color: "white"; font.pixelSize: 14; textFormat: Text.PlainText
                                                text: row.text; verticalAlignment: Text.AlignVCenter }
                        }
                    }
                    Btn { text: "Revert selected"; enabled: win.idle && win.chosen !== null
                          onClicked: { var c = win.chosen; win.confirm("Revert only \"" + c.name + "\"?", "Revert it", function() { app.revert(c.id) }) } }
                    Btn { text: viewer.visible ? "Hide contents" : "Read contents"; visible: app.files.length > 0; onClicked: viewer.visible = !viewer.visible }
                    ScrollView {
                        id: viewer; visible: false; Layout.fillWidth: true; Layout.preferredHeight: 200
                        TextArea { text: app.review; textFormat: TextEdit.PlainText; readOnly: true; color: "#d8d0ee"; font.family: "monospace"; font.pixelSize: 11
                                   background: Rectangle { color: "#05030a"; radius: 8 } }
                    }
                }

                Card {
                    heading: "2.  Publish to everyone"
                    RowLayout {
                        Hint { Layout.fillWidth: true; text: app.who === "" ? "GitHub: not signed in" : "GitHub: signed in as " + app.who }
                        Btn { text: app.who === "" ? "Sign in" : "Sign out"; enabled: win.idle; onClicked: app.who === "" ? app.signIn() : app.signOut() }
                    }
                    RowLayout {
                        visible: app.public === "no"
                        Hint { Layout.fillWidth: true; color: "#ffd479"; text: "One time only: the download package is private or not created yet. After your first publish, open it and set it to Public." }
                        Btn { text: "Open package settings"; onClicked: app.openPackage() }
                    }
                    Field { id: titleIn; Layout.fillWidth: true; placeholderText: "Title, for example: New video player" }
                    ScrollView {
                        Layout.fillWidth: true; Layout.preferredHeight: 100
                        TextArea { id: notesIn; wrapMode: TextEdit.Wrap; color: "white"; font.pixelSize: 14
                                   placeholderText: "Explain what this update does. Everyone will read this."; placeholderTextColor: "#8d81aa"
                                   background: Rectangle { color: "#0f0b1c"; radius: 9; border.color: "#3a2b61" } }
                    }
                    Btn { text: "Publish"; strong: true; enabled: win.idle && app.who !== "" && titleIn.text.trim() !== "" && notesIn.text.trim() !== ""
                          onClicked: win.confirm("Publish \"" + titleIn.text.trim() + "\" to everyone who has Rival OS?" + (app.files.length === 0 ? "\n\nNo change file is loaded: this publishes what is already on GitHub." : ""), "Continue",
                              function() { win.confirm("Are you sure? Did you test it?", "Yes, publish", function() { app.publish(titleIn.text, notesIn.text) }) }) }
                }

                Card {
                    heading: "3.  ISO for first-time installs"
                    RowLayout {
                        ComboBox { id: gpu; implicitWidth: 320; model: ["amd-or-intel", "nvidia-rtx-or-gtx16-and-newer"] }
                        Btn { text: "Build ISO"; enabled: win.idle && app.who !== ""; onClicked: win.confirm("Build a new ISO for " + gpu.currentText + "?", "Build", function() { app.buildIso(gpu.currentText) }) }
                        Btn { text: "Download ISO"; enabled: win.idle && app.who !== ""; onClicked: app.downloadIso() }
                    }
                }

                Card {
                    heading: "Progress"
                    Hint { text: app.status === "" ? "Press the button to see how your builds are doing." : app.status }
                    Btn { text: "Check progress"; enabled: win.idle && app.who !== ""; onClicked: app.progress() }
                    ScrollView {
                        visible: log.text !== ""; Layout.fillWidth: true; Layout.preferredHeight: 140
                        TextArea { id: log; readOnly: true; textFormat: TextEdit.PlainText; color: "#7dffb0"; font.family: "monospace"; font.pixelSize: 11
                                   background: Rectangle { color: "#05030a"; radius: 8 } }
                    }
                }
            }
        }
    }

    FileDialog {
        id: picker
        title: "Choose the change file"
        nameFilters: ["Rival changes (*.zip *.sh)"]
        onAccepted: app.load(selectedFile)
    }

    Dialog {
        id: ask
        property string question: ""
        property string yesText: "Yes"
        property var action: null
        anchors.centerIn: parent; modal: true; width: 440
        background: Rectangle { color: "#1d1535"; radius: 14; border.color: "#8b2be8" }
        contentItem: ColumnLayout {
            spacing: 14
            Text { Layout.fillWidth: true; wrapMode: Text.WordWrap; color: "white"; font.pixelSize: 15; textFormat: Text.PlainText; text: ask.question }
            RowLayout {
                Item { Layout.fillWidth: true }
                Btn { text: "Cancel"; onClicked: ask.close() }
                Btn { text: ask.yesText; strong: true; onClicked: { var f = ask.action; ask.close(); Qt.callLater(f) } }
            }
        }
    }

    Dialog {
        id: pwDialog
        anchors.centerIn: parent; modal: true; width: 460
        onClosed: { new1.text = ""; new2.text = ""; showNew.checked = false }
        background: Rectangle { color: "#1d1535"; radius: 14; border.color: "#8b2be8" }
        contentItem: ColumnLayout {
            spacing: 10
            Text { text: "Change the creator password"; color: "white"; font.pixelSize: 18; font.bold: true }
            Field { id: new1; Layout.fillWidth: true; placeholderText: "New password (8 or more characters)"; echoMode: showNew.checked ? TextInput.Normal : TextInput.Password }
            Field { id: new2; Layout.fillWidth: true; placeholderText: "Type the new password again"; echoMode: showNew.checked ? TextInput.Normal : TextInput.Password }
            Check { id: showNew; text: "Show what I type" }
            Text { visible: new2.text !== ""; text: new1.text === new2.text ? "They match" : "They do not match yet"
                   color: new1.text === new2.text ? "#7dffb0" : "#ff8096" }
            RowLayout {
                Item { Layout.fillWidth: true }
                Btn { text: "Cancel"; onClicked: pwDialog.close() }
                Btn { text: "Change password"; strong: true; enabled: new1.text.length >= 8 && new1.text === new2.text
                      onClicked: { var a = new1.text, b = new2.text; pwDialog.close()
                          win.confirm("Change the password now? Write it down: it cannot be recovered.", "Change it", function() { app.changePassword(a, b) }) } }
            }
        }
    }
}
