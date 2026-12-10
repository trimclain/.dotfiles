import QtQuick
import qs
import Quickshell
import Quickshell.Hyprland

Row {
    id: workspaces

    required property HyprlandMonitor monitor
    required property bool primary

    spacing: 2

    Repeater {
        model: {
            const defaults = workspaces.primary ? [1, 2, 3, 4, 5, 6] : [7, 8, 9];
            const active = Hyprland.workspaces.values;
            const local = active.filter(workspace => workspace.id > 0 && workspace.monitor === workspaces.monitor);
            const placeholders = defaults.filter(id => !active.some(workspace => workspace.id === id));
            return local.map(workspace => workspace.id).concat(placeholders).sort((a, b) => a - b);
        }

        delegate: Rectangle {
            id: tag
            required property int modelData
            readonly property var workspace: Hyprland.workspaces.values.find(workspace => workspace.id === modelData)
            readonly property bool focused: workspace?.focused ?? false
            readonly property bool urgent: workspace?.urgent ?? false
            readonly property bool occupied: (workspace?.toplevels.values.length ?? 0) > 0

            width: 24
            height: 24
            radius: 12
            color: pointer.containsMouse ? Theme.workspaceDim : focused ? Theme.accent : urgent ? Theme.workspaceUrgent : "transparent"

            Text {
                anchors.centerIn: parent
                text: tag.workspace?.name ?? tag.modelData.toString()
                color: pointer.containsMouse ? Theme.foreground
                       : tag.focused ? Theme.accent
                       : tag.urgent ? Theme.workspaceUrgent
                       : tag.workspace?.active ? Theme.surface
                       : tag.occupied ? Theme.foreground : Theme.workspaceDim
                font.family: Theme.fontFamily
                font.pixelSize: 13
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
