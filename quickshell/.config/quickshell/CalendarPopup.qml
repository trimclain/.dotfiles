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
    implicitWidth: fullYear ? 700 : 244
    implicitHeight: calendar.implicitHeight + 20
    color: Theme.surface
    grabFocus: true

    ColumnLayout {
        id: calendar
        anchors.fill: parent
        anchors.margins: 10
        spacing: 6

        Text {
            text: popup.now.getFullYear().toString()
            color: Theme.foreground
            font.family: Theme.fontFamily
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        GridLayout {
            columns: popup.fullYear ? 3 : 1
            columnSpacing: 12
            rowSpacing: 8
            Layout.fillWidth: true

            Repeater {
                model: popup.fullYear ? 12 : 1

                CalendarMonth {
                    required property int index
                    today: popup.now
                    month: popup.fullYear ? index : popup.now.getMonth()
                    Layout.fillWidth: true
                    Layout.preferredWidth: 200
                }
            }
        }
    }
}
