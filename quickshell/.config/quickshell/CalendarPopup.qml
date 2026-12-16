/*
System Requirements:
  - Quickshell and Qt Quick Layouts (qt6-declarative)
*/

import QtQuick
import qs
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: popup

    required property date now
    property bool fullYear: false

    function toggle(year: bool): void {
        if (visible && fullYear === year) {
            visible = false;
        } else {
            fullYear = year;
            visible = true;
        }
    }

    anchor.edges: Edges.Bottom | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    visible: false
    implicitWidth: fullYear ? Theme.calendar.yearPopupWidth : Theme.calendar.monthPopupWidth
    implicitHeight: calendar.implicitHeight + 2 * Theme.calendar.popupPadding
    color: Theme.calendar.background
    grabFocus: true

    ColumnLayout {
        id: calendar
        anchors.fill: parent
        anchors.margins: Theme.calendar.popupPadding
        spacing: Theme.calendar.headingSpacing

        Text {
            text: popup.now.getFullYear().toString()
            color: Theme.calendar.foreground
            font.family: Theme.calendar.fontFamily
            font.pointSize: Theme.calendar.fontPointSize
            font.bold: Theme.calendar.headingBold
            Layout.alignment: Qt.AlignHCenter
        }

        GridLayout {
            columns: popup.fullYear ? Theme.calendar.yearColumns : 1
            columnSpacing: Theme.calendar.columnSpacing
            rowSpacing: Theme.calendar.rowSpacing
            Layout.fillWidth: true

            Repeater {
                model: popup.fullYear ? 12 : 1

                CalendarMonth {
                    required property int index
                    today: popup.now
                    month: popup.fullYear ? index : popup.now.getMonth()
                    Layout.fillWidth: true
                    Layout.preferredWidth: Theme.calendar.monthWidth
                }
            }
        }
    }
}
