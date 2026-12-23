pragma ComponentBehavior: Bound

/*
System Requirements:
  - Qt Quick (qt6-declarative)
*/

/* Button-based power menu used by the status bar. Fonts and colors follow Theme.qml. */
import QtQuick
import qs

Column {
    id: actions

    required property var entries
    required property int currentIndex
    signal selectionRequested(int index)
    signal activated(int index)
    signal dismissed()

    spacing: 20

    Item {
        width: parent.width
        height: 28

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Power menu"
            color: Theme.menu.foreground
            font.family: Theme.menu.fontFamily
            font.pixelSize: Theme.menu.fontPixelSize + 2
            font.bold: true
        }

        Rectangle {
            anchors.right: parent.right
            width: 28
            height: 28
            radius: 14
            color: closePointer.containsMouse ? Theme.menu.selected : Theme.menu.powerButtonBackground
            Accessible.role: Accessible.Button
            Accessible.name: "Close power menu"
            Accessible.onPressAction: actions.dismissed()

            Text {
                anchors.centerIn: parent
                text: "×"
                color: Theme.menu.muted
                font.family: Theme.menu.fontFamily
                font.pixelSize: Theme.menu.fontPixelSize + 2
            }
            MouseArea {
                id: closePointer
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: actions.dismissed()
            }
        }
    }

    Row {
        width: parent.width
        spacing: Theme.menu.powerButtonSpacing

        Repeater {
            model: actions.entries

            Rectangle {
                id: button
                required property var modelData
                required property int index
                readonly property bool selected: actions.currentIndex === index
                width: (actions.width - (actions.entries.length - 1) * Theme.menu.powerButtonSpacing)
                    / actions.entries.length
                height: Theme.menu.powerButtonHeight
                radius: Theme.menu.powerButtonRadius
                color: selected ? Theme.menu.selected : Theme.menu.powerButtonBackground
                border.width: 1
                border.color: selected ? modelData.accent : Theme.menu.powerButtonBackground
                Accessible.role: Accessible.Button
                Accessible.name: modelData.title
                Accessible.onPressAction: actions.activated(index)

                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on border.color { ColorAnimation { duration: 120 } }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 12
                    spacing: 14

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: button.modelData.icon
                        color: button.modelData.accent
                        font.family: Theme.menu.fontFamily
                        font.pixelSize: Theme.menu.powerIconSize
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: button.modelData.title
                        color: Theme.menu.foreground
                        font.family: Theme.menu.fontFamily
                        font.pixelSize: Theme.menu.fontPixelSize - 2
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: actions.selectionRequested(button.index)
                    onPositionChanged: actions.selectionRequested(button.index)
                    onClicked: actions.activated(button.index)
                }
            }
        }
    }

    Text {
        width: parent.width
        text: "← →  Choose     Enter  Select     Esc  Close"
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        color: Theme.menu.muted
        font.family: Theme.menu.fontFamily
        font.pixelSize: Theme.menu.fontPixelSize - 5
    }
}
