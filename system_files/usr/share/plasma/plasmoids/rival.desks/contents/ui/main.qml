// Six small live pictures of the desktops: wallpaper plus the real windows where they sit
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
  id: root
  preferredRepresentation: fullRepresentation
  TaskManager.VirtualDesktopInfo { id: vd }
  TaskManager.ActivityInfo { id: act }
  P5Support.DataSource { id: sh; engine: "executable"; onNewData: src => disconnectSource(src) }
  // ask KWin directly to switch (desktop numbers start at 1)
  function go(n) { sh.connectSource("qdbus-qt6 org.kde.KWin /KWin org.kde.KWin.setCurrentDesktop " + n) }
  fullRepresentation: Item {
    id: full
    // two rows that always fit inside the taskbar, whatever its height
    readonly property int ch: Math.max(16, Math.min(32, Math.floor((height - 2) / 2)))
    readonly property int cw: Math.round(ch * 1.75)
    Layout.minimumWidth: 3 * cw + 6; Layout.preferredWidth: Layout.minimumWidth; Layout.maximumWidth: Layout.minimumWidth
    Layout.fillHeight: true
    clip: true
    Grid {
      anchors.centerIn: parent; columns: 3; spacing: 2
      Repeater {
        model: vd.desktopIds
        Rectangle {
          id: mini
          required property var modelData
          required property int index
          readonly property bool here: vd.currentDesktop === modelData
          width: full.cw; height: full.ch; clip: true; radius: 3; color: "#1a0b2e"
          Image { anchors.fill: parent; source: "file:///usr/share/rival-os/art/wallpaper.png"; sourceSize.width: 120; fillMode: Image.PreserveAspectCrop }
          TaskManager.TasksModel {
            id: wins
            virtualDesktop: mini.modelData; activity: act.currentActivity
            filterByVirtualDesktop: true; filterByActivity: true; filterMinimized: true
            groupMode: TaskManager.TasksModel.GroupDisabled; sortMode: TaskManager.TasksModel.SortLastActivated
          }
          Repeater {
            model: wins
            Rectangle {
              id: win
              required property var model
              required property int index
              readonly property rect g: model.Geometry
              readonly property real k: mini.width / Screen.width
              x: (g.x - Screen.virtualX) * k; y: (g.y - Screen.virtualY) * (mini.height / Screen.height)
              width: g.width * k; height: g.height * (mini.height / Screen.height)
              z: 100 - index
              color: "#2a1545"; border.color: "#d68cff"; border.width: 1
              visible: !model.IsMinimized
              Kirigami.Icon { anchors.centerIn: parent; width: Math.min(14, parent.width); height: width; source: win.model.decoration }
              Loader { anchors { fill: parent; margins: 1 }
                Component.onCompleted: { const ids = win.model.WinIdList; if (ids && ids.length) setSource("Thumb.qml", { uuid: String(ids[0]) }) } }
            }
          }
          Rectangle { anchors.fill: parent; color: "transparent"; radius: 3; z: 200
            border.color: mini.here ? "#00ff5a" : ma.containsMouse ? "#ffffff" : "#7b2cbf"; border.width: mini.here || ma.containsMouse ? 2 : 1 }
          Text { x: 3; y: 0; z: 201; text: mini.index + 1; color: "white"; font.pixelSize: 10; font.bold: true; style: Text.Outline; styleColor: "black" }
          MouseArea { id: ma; anchors.fill: parent; z: 202; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(mini.index + 1) }
        }
      }
    }
  }
}
