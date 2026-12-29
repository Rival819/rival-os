// Shared between the app manager on the desktop and the "Apps" button in the taskbar
pragma Singleton
import QtQuick
QtObject {
  property bool minimized: false      // manager is tucked into the taskbar
  property bool busy: false           // the goo is still flowing
  property point target: Qt.point(0, 0)  // screen position of the taskbar button
  signal restore()
}
