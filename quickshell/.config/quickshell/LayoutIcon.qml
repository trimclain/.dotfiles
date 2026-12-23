pragma ComponentBehavior: Bound

/*
System Requirements:
  - Qt Quick (qt6-declarative)
*/

import QtQuick
import qs

Item {
    id: icon

    required property string layout

    implicitWidth: Theme.bar.layoutIconSize
    implicitHeight: Theme.bar.layoutIconSize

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

            // Pane coordinates use a 14×14 design grid.
            x: modelData.x * icon.width / 14
            y: modelData.y * icon.height / 14
            width: modelData.width * icon.width / 14
            height: modelData.height * icon.height / 14
            radius: Theme.bar.layoutIconCornerRadius
            color: Theme.bar.foreground
            opacity: icon.layout === "scrolling" && index !== 1 ? Theme.bar.layoutSideOpacity : 1
        }
    }
}
