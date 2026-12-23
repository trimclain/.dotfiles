pragma ComponentBehavior: Bound

/*
System Requirements:
  - Qt Quick and Qt Quick Layouts (qt6-declarative)
*/

import QtQuick
import QtQuick.Layouts
import qs
import "CalendarModel.js" as Dates

ColumnLayout {
    id: calendar

    required property date today
    required property date selectedDate
    required property int month
    required property int year
    property bool compact: false
    property int firstDay: Theme.calendar.firstDayOfWeek
    readonly property var cells: Dates.monthCells(year, month, firstDay)
    signal selected(date day)
    signal monthRequested()
    spacing: Theme.calendar.monthSpacing

    CalendarButton {
        visible: calendar.compact
        text: Qt.locale().standaloneMonthName(calendar.month)
        highlighted: calendar.month === calendar.today.getMonth() && calendar.year === calendar.today.getFullYear()
        Layout.fillWidth: true
        onClicked: calendar.monthRequested()
    }

    GridLayout {
        columns: 8
        columnSpacing: 2
        rowSpacing: 2
        Layout.fillWidth: true

        Text {
            text: "W"
            color: Theme.calendar.outsideMonthForeground
            font.family: Theme.calendar.fontFamily
            font.pixelSize: calendar.compact ? 9 : 11
            horizontalAlignment: Text.AlignHCenter
            Layout.preferredWidth: calendar.compact ? 20 : 26
        }
        Repeater {
            model: 7
            Text {
                required property int index
                text: Qt.locale().dayName((calendar.firstDay + index) % 7, Locale.ShortFormat).slice(0, 2)
                color: Theme.calendar.weekdayForeground
                font.family: Theme.calendar.fontFamily
                font.pixelSize: calendar.compact ? 10 : 12
                horizontalAlignment: Text.AlignHCenter
                Layout.fillWidth: true
                Layout.preferredHeight: calendar.compact ? 16 : 24
            }
        }
        Repeater {
            model: 48
            Rectangle {
                id: cell
                required property int index
                readonly property bool weekLabel: index % 8 === 0
                // Number each row by its Thursday, including Sunday-first grids.
                readonly property date day: calendar.cells[Math.floor(index / 8) * 7
                    + (weekLabel ? (4 - calendar.firstDay + 7) % 7 : index % 8 - 1)]
                readonly property bool inMonth: day.getMonth() === calendar.month && day.getFullYear() === calendar.year
                readonly property bool isToday: !weekLabel && Dates.sameDay(day, calendar.today)
                readonly property bool isSelected: !weekLabel && Dates.sameDay(day, calendar.selectedDate)
                Layout.fillWidth: !weekLabel
                Layout.preferredWidth: weekLabel ? (calendar.compact ? 20 : 26) : 24
                Layout.preferredHeight: calendar.compact ? 19 : Theme.calendar.dayCellHeight
                radius: Theme.calendar.dayCornerRadius
                color: isToday ? Theme.calendar.todayBackground
                               : mouse.containsMouse && !weekLabel ? Theme.calendar.hoverBackground
                               : isSelected ? Theme.calendar.selectedBackground : "transparent"
                border.width: isSelected ? 1 : 0
                border.color: Theme.calendar.todayBackground

                Text {
                    anchors.centerIn: parent
                    text: cell.weekLabel ? Dates.isoWeek(cell.day) : cell.day.getDate()
                    color: cell.isToday ? Theme.calendar.todayForeground
                         : cell.weekLabel || !cell.inMonth ? Theme.calendar.outsideMonthForeground
                         : Theme.calendar.foreground
                    font.family: Theme.calendar.fontFamily
                    font.pixelSize: calendar.compact ? 10 : 13
                    font.bold: cell.isToday || cell.isSelected
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    enabled: !cell.weekLabel
                    hoverEnabled: true
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: calendar.selected(cell.day)
                }
            }
        }
    }
}
