import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import Rival.State

PlasmoidItem {
  id: root
  preferredRepresentation: fullRepresentation
  Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
  fullRepresentation: Item {
    id: slot
    // takes no room until the manager is minimized
    readonly property int want: RivalState.minimized ? 58 : 0
    Layout.minimumWidth: want; Layout.preferredWidth: want; Layout.maximumWidth: want
    // where the button is on the screen: the panel is centred at the bottom
    function locate() {
      const win = slot.Window.window
      if (!win) return
      const p = slot.mapToItem(null, slot.width / 2, slot.height / 2)
      RivalState.target = Qt.point((Screen.width - win.width) / 2 + p.x, Screen.height - win.height - 8 + p.y)
    }
    Timer { interval: 120; running: RivalState.minimized; repeat: true; onTriggered: slot.locate() }
    AppsButton {
      id: btn
      anchors.centerIn: parent
      visible: RivalState.minimized
      opacity: RivalState.busy ? 0.35 : 1
      onClicked: if (!RivalState.busy) { slot.locate(); RivalState.restore() }
    }
    Connections { target: RivalState; function onBusyChanged() { if (!RivalState.busy && RivalState.minimized) btn.pulse() } }
  }
}
