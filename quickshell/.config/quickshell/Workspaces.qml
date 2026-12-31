pragma ComponentBehavior: Bound

import QtQuick
import qs
import Quickshell
import Quickshell.Hyprland

Row {
    id: workspaces

    required property HyprlandMonitor monitor
    required property bool primary

    // Keep delegates in place when workspace objects change but their IDs stay the same.
    readonly property string workspaceIds: {
        const ids = new Set(primary ? [1, 2, 3, 4, 5, 6] : [7, 8, 9]);
        for (const workspace of Hyprland.workspaces.values) {
            // Keep the placeholder until a new workspace has a monitor.
            if (workspace.id <= 0 || !workspace.monitor)
                continue;
            if (workspace.monitor === monitor)
                ids.add(workspace.id);
            else
                ids.delete(workspace.id);
        }
        return [...ids].sort((a, b) => a - b).join(",");
    }

    spacing: Theme.bar.workspaceSpacing

    Repeater {
        model: workspaces.workspaceIds ? workspaces.workspaceIds.split(",").map(Number) : []

        delegate: Rectangle {
            id: tag
            required property int modelData
            readonly property var workspace: Hyprland.workspaces.values.find(workspace => workspace.id === modelData)
            readonly property bool focused: workspace?.focused ?? false
            readonly property bool active: workspace?.active ?? false
            readonly property bool urgent: workspace?.urgent ?? false
            readonly property bool occupied: (workspace?.toplevels.values.length ?? 0) > 0

            width: Theme.bar.workspaceSize
            height: Theme.bar.workspaceSize
            radius: Theme.bar.workspaceCornerRadius
            color: focused ? Theme.bar.accent
                   : pointer.containsMouse ? Theme.bar.workspaceDim
                   : urgent ? Theme.bar.workspaceUrgent : "transparent"
            border.color: Theme.bar.workspaceDim
            border.width: active && !focused && !pointer.containsMouse && !urgent ? 1 : 0

            Text {
                anchors.centerIn: parent
                text: tag.workspace?.name ?? tag.modelData.toString()
                color: tag.focused ? Theme.bar.accent
                       : pointer.containsMouse ? Theme.bar.foreground
                       : tag.urgent ? Theme.bar.workspaceUrgent
                       : tag.occupied ? Theme.bar.foreground : Theme.bar.workspaceDim
                font.family: Theme.bar.fontFamily
                font.pixelSize: Theme.bar.fontPixelSize
                font.bold: true
            }

            MouseArea {
                id: pointer
                anchors.fill: parent
                hoverEnabled: true

                onClicked: mouse => {
                    const id = tag.modelData;
                    if (mouse.modifiers & Qt.AltModifier) {
                        Hyprland.dispatch("hl.dsp.window.move({ workspace = " + id + ", follow = false })");
                    } else if (tag.workspace) {
                        tag.workspace.activate();
                    } else if (workspaces.monitor) {
                        Quickshell.execDetached(["hyprctl", "eval",
                            "hl.dispatch(hl.dsp.focus({ monitor = " + workspaces.monitor.id
                            + " })); hl.dispatch(hl.dsp.focus({ workspace = " + id + " }))"]);
                    }
                }
            }
        }
    }
}
