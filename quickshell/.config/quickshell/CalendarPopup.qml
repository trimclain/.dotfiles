pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell with Qt Quick Controls, Layouts, and Qt 6 Wayland support (qt6-wayland)
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs
import "CalendarModel.js" as Dates

PopupWindow {
    id: popup

    required property date now
    property bool fullYear: false
    property date selectedDate: now
    readonly property var progress: Dates.yearProgress(now)
    readonly property int distance: Dates.dayNumber(selectedDate) - Dates.dayNumber(now)
    property real wheelRemainder: 0

    function goToToday(): void {
        selectedDate = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 12);
    }

    function toggle(year: bool): void {
        if (visible && fullYear === year) {
            visible = false;
        } else {
            if (!visible)
                goToToday();
            fullYear = year;
            visible = true;
        }
    }

    function move(steps: int): void {
        const next = Dates.shiftMonth(selectedDate, steps * (fullYear ? 12 : 1));
        if (next.getFullYear() >= 100 && next.getFullYear() <= 9999)
            selectedDate = next;
    }

    function select(day: date): void {
        if (day.getFullYear() < 100 || day.getFullYear() > 9999)
            return;
        selectedDate = day;
        fullYear = false;
    }

    function copyDate(): void {
        Quickshell.clipboardText = Qt.formatDate(selectedDate, "yyyy-MM-dd");
        copyFeedback.restart();
    }

    onSelectedDateChanged: copyFeedback.stop()
    onVisibleChanged: {
        if (visible) {
            wheelRemainder = 0;
            content.forceActiveFocus();
        }
    }

    anchor.edges: Edges.Bottom | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    visible: false
    implicitWidth: Math.min(fullYear ? Theme.calendar.yearPopupWidth : Theme.calendar.monthPopupWidth,
                            (screen?.width ?? 1920) - 24)
    implicitHeight: Math.min(calendar.implicitHeight + 2 * Theme.calendar.popupPadding,
                             (screen?.height ?? 1080) - Theme.bar.height - 24)
    color: "transparent"
    grabFocus: true

    Timer { id: copyFeedback; interval: 1600 }

    Rectangle {
        anchors.fill: parent
        radius: Theme.calendar.cornerRadius
        color: Theme.calendar.background
        border.color: Theme.calendar.hoverBackground
    }

    FocusScope {
        id: content
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            event.accepted = true;
            switch (event.key) {
            case Qt.Key_Escape: popup.visible = false; break;
            case Qt.Key_Left: case Qt.Key_H: case Qt.Key_PageUp: popup.move(-1); break;
            case Qt.Key_Right: case Qt.Key_L: case Qt.Key_PageDown: popup.move(1); break;
            case Qt.Key_Up: case Qt.Key_K: popup.move(popup.fullYear ? -1 : -12); break;
            case Qt.Key_Down: case Qt.Key_J: popup.move(popup.fullYear ? 1 : 12); break;
            case Qt.Key_T: case Qt.Key_Home: popup.goToToday(); break;
            case Qt.Key_Y: popup.fullYear = !popup.fullYear; break;
            case Qt.Key_C: popup.copyDate(); break;
            case Qt.Key_Return: case Qt.Key_Enter: popup.fullYear = false; break;
            default: event.accepted = false;
            }
        }

        ScrollView {
            id: scroller
            anchors.fill: parent
            anchors.margins: Theme.calendar.popupPadding
            contentWidth: availableWidth
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                id: calendar
                width: scroller.availableWidth
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14
                    Text {
                        text: Qt.formatDate(popup.now, "dd")
                        color: Theme.calendar.todayBackground
                        font.family: Theme.calendar.fontFamily
                        font.pixelSize: 48
                        font.bold: true
                    }
                    ColumnLayout {
                        spacing: 2
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: Qt.formatDate(popup.now, "dddd")
                            color: Theme.calendar.foreground
                            font.family: Theme.calendar.fontFamily
                            font.pixelSize: 18
                            font.bold: true
                        }
                        Text {
                            Layout.fillWidth: true
                            text: Qt.locale().standaloneMonthName(popup.now.getMonth()) + " " + popup.now.getFullYear()
                            color: Theme.calendar.weekdayForeground
                            font.family: Theme.calendar.fontFamily
                            font.pixelSize: 12
                        }
                    }
                    CalendarButton {
                        text: "×"
                        help: "Close · Esc"
                        onClicked: popup.visible = false
                    }
                }

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.calendar.hoverBackground }

                RowLayout {
                    Layout.fillWidth: true
                    CalendarButton { text: "‹"; help: "Previous · Left"; onClicked: popup.move(-1) }
                    CalendarButton {
                        Layout.fillWidth: true
                        text: popup.fullYear ? popup.selectedDate.getFullYear().toString()
                              : Qt.locale().standaloneMonthName(popup.selectedDate.getMonth()) + " " + popup.selectedDate.getFullYear()
                        highlighted: true
                        help: "Switch month / year view · Y"
                        onClicked: popup.fullYear = !popup.fullYear
                    }
                    CalendarButton { text: "›"; help: "Next · Right"; onClicked: popup.move(1) }
                    CalendarButton { text: "Today"; help: "Return to today · T"; onClicked: popup.goToToday() }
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
                            selectedDate: popup.selectedDate
                            year: popup.selectedDate.getFullYear()
                            month: popup.fullYear ? index : popup.selectedDate.getMonth()
                            compact: popup.fullYear
                            Layout.fillWidth: true
                            Layout.preferredWidth: 200
                            onSelected: day => popup.select(day)
                            onMonthRequested: popup.select(Dates.shiftMonth(popup.selectedDate, index - popup.selectedDate.getMonth()))
                        }
                    }
                    WheelHandler {
                        enabled: !popup.fullYear
                        onWheel: event => {
                            popup.wheelRemainder += event.angleDelta.y;
                            const steps = Math.trunc(popup.wheelRemainder / 120);
                            if (steps !== 0) {
                                popup.move(-steps);
                                popup.wheelRemainder -= steps * 120;
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.calendar.hoverBackground }

                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        spacing: 3
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: Qt.formatDate(popup.selectedDate, "ddd, d MMM yyyy")
                            color: Theme.calendar.foreground
                            font.family: Theme.calendar.fontFamily
                            font.pixelSize: 12
                            font.bold: true
                        }
                        Text {
                            Layout.fillWidth: true
                            text: "Week " + Dates.isoWeek(popup.selectedDate) + " · "
                                  + (popup.distance === 0 ? "Today" : popup.distance === 1 ? "Tomorrow"
                                     : popup.distance === -1 ? "Yesterday" : popup.distance > 0
                                     ? "In " + popup.distance + " days" : -popup.distance + " days ago")
                            color: Theme.calendar.weekdayForeground
                            font.family: Theme.calendar.fontFamily
                            font.pixelSize: 11
                        }
                    }
                    CalendarButton {
                        text: copyFeedback.running ? "Copied" : "Copy"
                        help: "Copy selected date as YYYY-MM-DD · C"
                        onClicked: popup.copyDate()
                    }
                }

                ColumnLayout {
                    spacing: 6
                    Layout.fillWidth: true
                    Text {
                        text: popup.now.getFullYear() + " · Day " + popup.progress.day + " / " + popup.progress.total
                              + " · " + Math.floor(popup.progress.fraction * 100) + "% complete"
                        color: Theme.calendar.weekdayForeground
                        font.family: Theme.calendar.fontFamily
                        font.pixelSize: 11
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 4
                        radius: 2
                        color: Theme.calendar.hoverBackground
                        Rectangle {
                            width: parent.width * popup.progress.fraction
                            height: parent.height
                            radius: parent.radius
                            color: Theme.calendar.todayBackground
                        }
                    }
                }
            }
        }
    }
}
