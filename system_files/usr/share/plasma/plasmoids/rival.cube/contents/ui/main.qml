import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager
import org.kde.ksysguard.process as Process
import Rival.State

PlasmoidItem {
  preferredRepresentation: fullRepresentation
  Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
  TaskManager.TasksModel { id: all; groupMode: TaskManager.TasksModel.GroupDisabled; filterByVirtualDesktop: false }
  fullRepresentation: Item {
    id: face
    property int page: 0
    property real shown: 1          // how solid the panel is (0 while tucked away)
    property var venom: null
    // flow into the taskbar (away = true) or back out onto the desktop
    function flow(away) {
      if (RivalState.busy) return
      RivalState.busy = true
      if (away) RivalState.minimized = true   // makes the button appear so the goo has somewhere to go
      settle.away = away
      settle.start()
    }
    Timer { id: settle; interval: 280; property bool away
      onTriggered: {
        const c = Qt.createComponent("Venom.qml")
        const p = face.mapToItem(null, 0, 0)
        face.venom = c.status === Component.Ready ? c.createObject(face, { from: Qt.rect(p.x, p.y, face.width, face.height), to: RivalState.target }) : null
        if (!face.venom) { console.warn("venom:", c.errorString()); face.shown = away ? 0 : 1; face.done(away); return }
        face.venom.t = away ? 0.001 : 0.999
        face.venom.visible = true
        run.away = away; run.restart()
      }
    }
    SequentialAnimation { id: run
      property bool away
      ParallelAnimation {
        NumberAnimation { target: face.venom; property: "t"; from: run.away ? 0.001 : 0.999; to: run.away ? 0.999 : 0.001; duration: 1100; easing.type: Easing.InOutSine }
        SequentialAnimation {
          PauseAnimation { duration: run.away ? 0 : 880 }
          NumberAnimation { target: face; property: "shown"; to: run.away ? 0 : 1; duration: 220 }
        }
      }
      ScriptAction { script: face.done(run.away) }
    }
    function done(away) {
      if (venom) { venom.destroy(); venom = null }
      if (!away) RivalState.minimized = false
      RivalState.busy = false
      Plasmoid.configuration.minimized = away
    }
    Connections { target: RivalState; function onRestore() { face.flow(false) } }
    // stays tucked away after a restart if that is how you left it
    Component.onCompleted: if (Plasmoid.configuration.minimized) { face.shown = 0; RivalState.minimized = true }
    Layout.minimumWidth: 300; Layout.minimumHeight: 360
    transform: Rotation { id: turn; origin.x: face.width/2; axis { x: 0; y: 1; z: 0 } }
    SequentialAnimation { id: flip
      property int next: 0
      NumberAnimation { target: turn; property: "angle"; from: 0; to: 90; duration: 200 }
      ScriptAction { script: face.page = flip.next }
      NumberAnimation { target: turn; property: "angle"; from: -90; to: 0; duration: 250; easing.type: Easing.OutBack } }
    Rectangle { anchors.fill: parent; radius: 16; color: "#e60e0a16"; border.color: "#9d4edd"; border.width: 2; opacity: face.shown; visible: opacity > 0 }
    ColumnLayout {
      anchors { fill: parent; margins: 12 }
      opacity: face.shown; visible: opacity > 0; enabled: !RivalState.busy
      RowLayout {
        PC.Button { text: "Apps"; checked: face.page === 0; onClicked: if (face.page) { flip.next = 0; flip.restart() } }
        PC.Button { text: "System"; checked: face.page === 1; onClicked: if (!face.page) { flip.next = 1; flip.restart() } }
        Item { Layout.fillWidth: true }
        PC.Button { text: "Minimize"; icon.name: "window-minimize"; onClicked: face.flow(true) }
      }
      RowLayout {
        visible: face.page === 0; Layout.fillWidth: true
        property bool asking: false
        id: closer
        PC.Button { visible: !closer.asking; Layout.fillWidth: true; icon.name: "window-close"; text: "Close all apps"; enabled: all.count > 0; onClicked: closer.asking = true }
        PC.Label { visible: closer.asking; Layout.fillWidth: true; text: "Close ALL open apps?"; color: "#ff8a80" }
        PC.Button { visible: closer.asking; text: "Yes"
          onClicked: { for (let i = all.count - 1; i >= 0; i--) all.requestClose(all.makeModelIndex(i)); closer.asking = false } }
        PC.Button { visible: closer.asking; text: "No"; onClicked: closer.asking = false }
      }
      ListView {
        Layout.fillWidth: true; Layout.fillHeight: true; clip: true; visible: face.page === 0; model: all
        delegate: PC.ItemDelegate {
          id: row
          required property var model
          required property int index
          width: ListView.view.width
          contentItem: RowLayout {
            Kirigami.Icon { source: row.model.decoration; Layout.preferredWidth: 24; Layout.preferredHeight: 24 }
            PC.Label { text: row.model.display; elide: Text.ElideRight; Layout.fillWidth: true }
            PC.ToolButton { icon.name: "window-close"; onClicked: all.requestClose(all.makeModelIndex(row.index)) }
          }
          onClicked: all.requestActivate(all.makeModelIndex(index))
        }
      }
      Loader {
        Layout.fillWidth: true; Layout.fillHeight: true; visible: face.page === 1; active: visible
        sourceComponent: ListView {
          clip: true
          model: Process.ProcessDataModel { flatList: true; enabledAttributes: ["name"] }
          delegate: PC.Label { required property var model; width: ListView.view.width; text: model.display }
        }
      }
    }
  }
}
