import QtQuick
import QtQuick.Controls.Basic

CheckBox {
    id: c
    contentItem: Text { text: c.text; color: "#d8d0ee"; font.pixelSize: 14; leftPadding: c.indicator.width + 8; verticalAlignment: Text.AlignVCenter }
}
