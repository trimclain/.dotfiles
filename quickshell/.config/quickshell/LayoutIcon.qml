/*
System Requirements:
  - Qt Quick (qt6-declarative)
*/

import QtQuick
import qs

Item {
    id: icon

    required property string layout

    implicitWidth: 14
    implicitHeight: 14

    readonly property var panes: ({
        // Dwindle recursively splits the right-hand pane.
        dwindle: [
            Qt.rect(1, 1, 6, 12), Qt.rect(8, 1, 5, 7),
            Qt.rect(8, 9, 2, 4), Qt.rect(11, 9, 2, 2), Qt.rect(11, 12, 2, 1)
        ],
        // Master has a large pane on the left and a stack on the right.
        master: [
            Qt.rect(1, 1, 7, 12), Qt.rect(9, 1, 4, 3),
            Qt.rect(9, 5, 4, 4), Qt.rect(9, 10, 4, 3)
        ],
        // Scrolling has a focused column with neighbors peeking in on either side.
        scrolling: [
            Qt.rect(0, 3, 2, 8), Qt.rect(4, 1, 6, 12), Qt.rect(12, 3, 2, 8)
        ]
    })

    Repeater {
        model: icon.panes[icon.layout] ?? [Qt.rect(1, 1, 12, 12)]

        Rectangle {
            required property rect modelData
            required property int index

            x: modelData.x
            y: modelData.y
            width: modelData.width
            height: modelData.height
            radius: 1
            color: Theme.foreground
            opacity: icon.layout === "scrolling" && index !== 1 ? 0.55 : 1
        }
    }
}
