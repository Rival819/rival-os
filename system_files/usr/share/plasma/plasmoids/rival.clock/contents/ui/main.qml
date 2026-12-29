import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
  id: root
  preferredRepresentation: compactRepresentation
  compactRepresentation: MouseArea {
    Layout.minimumWidth: face.implicitWidth; Layout.preferredWidth: face.implicitWidth
    onClicked: root.expanded = !root.expanded
    ClockFace { id: face; anchors.centerIn: parent; width: implicitWidth; height: Math.min(parent.height, implicitHeight) }
  }
  fullRepresentation: CalendarPage { Layout.minimumWidth: 320; Layout.minimumHeight: 300 }
}
