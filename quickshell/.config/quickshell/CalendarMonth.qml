/*
System Requirements:
  - Qt Quick Controls and Qt Quick Layouts (qt6-declarative)
*/

import QtQuick
import qs
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: calendar

    required property date today
    required property int month
    spacing: 2

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.locale().standaloneMonthName(calendar.month)
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.bold: true
    }

    DayOfWeekRow {
        Layout.fillWidth: true
        delegate: Text {
            required property string shortName
            text: shortName
            horizontalAlignment: Text.AlignHCenter
            color: Theme.mutedForeground
            font.family: Theme.fontFamily
        }
    }

    MonthGrid {
        Layout.fillWidth: true
        implicitHeight: 104
        month: calendar.month
        year: calendar.today.getFullYear()

        delegate: Rectangle {
            required property var model
            readonly property bool today: model.month === calendar.today.getMonth()
                                          && model.day === calendar.today.getDate()
                                          && model.month === calendar.month
            radius: 5
            color: today ? Theme.accent : "transparent"

            Text {
                anchors.centerIn: parent
                text: model.day
                color: today ? Theme.background : model.month === calendar.month ? Theme.foreground : Theme.dimForeground
                font.family: Theme.fontFamily
            }
        }
    }
}
