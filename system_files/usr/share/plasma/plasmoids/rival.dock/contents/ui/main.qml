import QtQuick
import QtQuick.Layouts
import QtMultimedia
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager

PlasmoidItem {
  id: root
  preferredRepresentation: fullRepresentation
  readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
  TaskManager.VirtualDesktopInfo { id: vd }
  TaskManager.ActivityInfo { id: act }
  TaskManager.TasksModel {
    id: tasks
    virtualDesktop: vd.currentDesktop; activity: act.currentActivity
    filterByVirtualDesktop: true; filterByActivity: true
    groupMode: TaskManager.TasksModel.GroupApplications
    sortMode: TaskManager.TasksModel.SortManual
    launcherList: ["applications:steam.desktop", "applications:__BROWSER__", "applications:org.kde.dolphin.desktop", "applications:org.kde.konsole.desktop", "applications:systemsettings.desktop", "applications:rival-updates.desktop"]
  }
  P5Support.DataSource { id: sh; engine: "executable"; onNewData: src => disconnectSource(src)
    function run(c) { connectSource(c) } }
  SoundEffect { id: drop; source: Qt.resolvedUrl("../sounds/drop.wav"); volume: 0.6 }

  fullRepresentation: ListView {
    id: list
    property real hover: -1000
    readonly property int cell: 54
    orientation: root.vertical ? ListView.Vertical : ListView.Horizontal
    Layout.preferredWidth: root.vertical ? cell : Math.max(cell, (count+1)*cell + 30)
    Layout.preferredHeight: root.vertical ? Math.max(cell, (count+1)*cell + 30) : cell
    model: tasks; interactive: false
    header: Item { width: list.cell; height: list.cell
      Kirigami.Icon { anchors.centerIn: parent; width: 38; height: 38; source: "draw-cuboid"; color: "#d68cff"; isMask: true; scale: cb.containsMouse ? 1.4 : 1; Behavior on scale { NumberAnimation { duration: 120 } } }
      MouseArea { id: cb; anchors.fill: parent; hoverEnabled: true; onClicked: { drop.play(); sh.run("qdbus-qt6 org.kde.kglobalaccel /component/kwin invokeShortcut RivalCube") } }
      PC.ToolTip.text: "Turn the cube (Meta+C)"; PC.ToolTip.visible: cb.containsMouse }
    HoverHandler {
      onPointChanged: list.hover = root.vertical ? point.position.y : point.position.x
      onHoveredChanged: if (!hovered) list.hover = -1000
    }
    delegate: Item {
      id: it
      required property var model
      required property int index
      width: list.cell; height: list.cell
      readonly property real near: Math.max(0, 1 - Math.abs((root.vertical ? y + height/2 : x + width/2) - list.hover)/110)
      z: near
      Kirigami.Icon {
        id: icon
        anchors.centerIn: parent; width: 38; height: 38
        source: it.model.decoration
        scale: 1 + 0.55*it.near
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
        transform: [
          Translate { id: hop },
          Rotation { id: flip; origin.x: 19; origin.y: 19; axis { x: 0; y: 1; z: 0 } }
        ]
      }
      Rectangle { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        width: it.model.IsActive ? 20 : 6; height: 4; radius: 2; color: "#c77dff"; visible: !it.model.IsLauncher
        Behavior on width { NumberAnimation { duration: 180 } } }
      Repeater { id: boom; model: 12
        Rectangle { id: dot; required property int index
          property real r: 0
          width: 5; height: 5; radius: 3; color: "#d7aaff"
          x: 24 + Math.cos(index*Math.PI/6)*r; y: 24 + Math.sin(index*Math.PI/6)*r
          opacity: r > 0 ? 1 - r/44 : 0
          NumberAnimation on r { id: go; from: 1; to: 44; duration: 450; running: false; easing.type: Easing.OutCubic }
          function fire() { go.restart() }
        }
      }
      SequentialAnimation { id: bounce; loops: 3
        NumberAnimation { target: hop; property: "y"; to: -20; duration: 180; easing.type: Easing.OutQuad }
        NumberAnimation { target: hop; property: "y"; to: 0; duration: 320; easing.type: Easing.OutBounce } }
      NumberAnimation { id: swivel; target: flip; property: "angle"; from: 0; to: 360; duration: 600; easing.type: Easing.InOutCubic }
      function launchFx() {
        drop.play(); swivel.restart(); bounce.restart()
        for (let i = 0; i < boom.count; i++) boom.itemAt(i).fire()
      }
      MouseArea {
        anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: m => {
          const i = tasks.makeModelIndex(it.index)
          if (m.button === Qt.RightButton) menu.popup()
          else if (m.button === Qt.MiddleButton || it.model.IsLauncher) { it.launchFx(); tasks.requestNewInstance(i) }
          else if (it.model.IsActive) tasks.requestToggleMinimized(i)
          else { swivel.restart(); tasks.requestActivate(i) }
        }
      }
      PC.Menu { id: menu
        PC.MenuItem { text: "New window"; onClicked: { it.launchFx(); tasks.requestNewInstance(tasks.makeModelIndex(it.index)) } }
        PC.MenuItem { text: it.model.HasLauncher ? "Unpin" : "Pin"
          onClicked: it.model.HasLauncher ? tasks.requestRemoveLauncher(it.model.LauncherUrlWithoutIcon) : tasks.requestAddLauncher(it.model.LauncherUrlWithoutIcon) }
        PC.MenuItem { text: "Close"; enabled: !it.model.IsLauncher; onClicked: tasks.requestClose(tasks.makeModelIndex(it.index)) }
      }
      PC.ToolTip.text: it.model.display
      PC.ToolTip.visible: near > 0.75
    }
  }
}
