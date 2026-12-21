/*
System Requirements:
  - Qt Quick and Qt Quick Controls (qt6-declarative)
*/

import QtQuick
import QtQuick.Controls
import qs

Button {
    id: control
    property string help: ""
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    implicitHeight: 30
    implicitWidth: Math.max(30, implicitContentWidth + 16)
    padding: 6
    Accessible.name: help || text

    contentItem: Text {
        text: control.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: control.highlighted ? Theme.calendar.todayBackground : Theme.calendar.foreground
        font.family: Theme.calendar.fontFamily
        font.pixelSize: 13
        font.bold: control.highlighted
    }
    background: Rectangle {
        radius: Theme.calendar.dayCornerRadius
        color: control.down ? Theme.calendar.selectedBackground
                           : control.hovered || control.highlighted ? Theme.calendar.hoverBackground : "transparent"
    }
    ToolTip.visible: hovered && help !== ""
    ToolTip.text: help
    ToolTip.delay: Theme.bar.tooltipDelay
}
