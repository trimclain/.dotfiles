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
    spacing: Theme.calendar.monthSpacing

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.locale().standaloneMonthName(calendar.month)
        color: Theme.calendar.foreground
        font.family: Theme.calendar.fontFamily
        font.pointSize: Theme.calendar.fontPointSize
        font.bold: Theme.calendar.headingBold
    }

    DayOfWeekRow {
        Layout.fillWidth: true
        delegate: Text {
            required property string shortName
            text: shortName
            horizontalAlignment: Text.AlignHCenter
            color: Theme.calendar.weekdayForeground
            font.family: Theme.calendar.fontFamily
            font.pointSize: Theme.calendar.fontPointSize
        }
    }

    MonthGrid {
        Layout.fillWidth: true
        implicitHeight: Theme.calendar.dayGridHeight
        month: calendar.month
        year: calendar.today.getFullYear()

        delegate: Rectangle {
            required property var model
            readonly property bool today: model.month === calendar.today.getMonth()
                                          && model.day === calendar.today.getDate()
                                          && model.month === calendar.month
            radius: Theme.calendar.dayCornerRadius
            color: today ? Theme.calendar.todayBackground : "transparent"

            Text {
                anchors.centerIn: parent
                text: model.day
                color: today ? Theme.calendar.todayForeground : model.month === calendar.month ? Theme.calendar.foreground : Theme.calendar.outsideMonthForeground
                font.family: Theme.calendar.fontFamily
                font.pointSize: Theme.calendar.fontPointSize
            }
        }
    }
}
