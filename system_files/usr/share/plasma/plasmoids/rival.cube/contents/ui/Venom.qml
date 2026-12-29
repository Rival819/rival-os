import QtQuick
import QtQuick.Window
import org.kde.layershell as LayerShell

Window {
  id: win
  property alias t: goo.t
  property alias from: goo.from
  property alias to: goo.to
  width: Screen.width; height: Screen.height
  color: "transparent"
  flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
  LayerShell.Window.layer: LayerShell.Window.LayerOverlay
  LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
  LayerShell.Window.exclusionZone: -1
  LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
  Goo { id: goo; anchors.fill: parent }
}
