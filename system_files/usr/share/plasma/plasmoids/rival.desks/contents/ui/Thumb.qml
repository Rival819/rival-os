// real window picture; if this cannot load, the app icon underneath stays
import QtQuick
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TaskManager
PipeWire.PipeWireSourceItem {
  property string uuid
  nodeId: cast.nodeId
  TaskManager.ScreencastingRequest { id: cast; uuid: parent.uuid }
}
