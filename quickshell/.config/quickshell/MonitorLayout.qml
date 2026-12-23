pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell with Qt 6 Wayland support (qt6-wayland)
  - Hyprland with Lua config, and hyprctl (hyprland)
  - This repo's monitor-layout script in ~/.local/bin (installed with bin)
*/

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs

// Chooser for this repo's monitor-layout script (two-display layouts only).
// Quickshell selects a concrete window backend at runtime.
PanelWindow { // qmllint disable uncreatable-type
    id: chooser

    // scanCode is the xkb keycode of the key on a US layout, so shortcuts
    // match the physical key regardless of the active keyboard layout.
    readonly property var options: [
        { flag: "--first", key: "1", scanCode: 10, label: "First display", primary: 0, needsSecond: false },
        { flag: "--second", key: "2", scanCode: 11, label: "Second display", primary: 1, needsSecond: true },
        { flag: "--extend", key: "E", scanCode: 26, label: "Extend", primary: -1, needsSecond: true },
        { flag: "--duplicate", key: "D", scanCode: 40, label: "Duplicate", primary: -1, needsSecond: true }
    ]

    property var outputs: []
    property bool loading: false
    property string queryError: ""
    property int currentIndex: 0

    // Match monitor-layout: a built-in panel comes first, otherwise the first output.
    readonly property var firstOutput: outputs.find(output => /^(eDP|LVDS|DSI)/.test(output.name)) ?? outputs[0] ?? null
    readonly property var secondOutput: outputs.find(output => output !== firstOutput) ?? null
    readonly property string currentFlag: {
        const first = firstOutput && !firstOutput.disabled;
        const second = secondOutput && !secondOutput.disabled;
        if (first && second)
            return [firstOutput, secondOutput].some(output => output.mirrorOf !== "none") ? "--duplicate" : "--extend";
        return first ? "--first" : second ? "--second" : "";
    }
    readonly property string errorMessage: {
        if (queryError)
            return queryError;
        if (applier.running || applier.lastExitCode === 0)
            return "";
        if (!applier.didStart)
            return "Could not run ~/.local/bin/monitor-layout";
        const lines = applyErrors.text.trim().split("\n");
        return lines[lines.length - 1] || "monitor-layout failed";
    }

    function available(index: int): bool {
        const option = options[index];
        return !loading && !!option && !!firstOutput && (!option.needsSecond || !!secondOutput);
    }

    function toggle(target: ShellScreen): void {
        if (applier.running)
            return;
        if (visible && screen === target) {
            visible = false;
            return;
        }
        screen = target;
        outputs = [];
        queryError = "";
        applier.lastExitCode = 0;
        loading = true;
        visible = true;
        keys.forceActiveFocus();
        if (!query.running) {
            query.didStart = false;
            query.running = true;
        }
    }

    function move(delta: int): void {
        for (let index = currentIndex + delta; index >= 0 && index < options.length; index += delta) {
            if (available(index)) {
                currentIndex = index;
                return;
            }
        }
    }

    function activate(index: int): void {
        if (!available(index) || applier.running)
            return;
        currentIndex = index;
        applier.lastExitCode = 0;
        applier.didStart = false;
        applier.command = [Quickshell.env("HOME") + "/.local/bin/monitor-layout", options[index].flag];
        applier.running = true;
    }

    function activateKey(scanCode: int): bool {
        const index = options.findIndex(option => option.scanCode === scanCode);
        if (index < 0)
            return false;
        activate(index);
        return true;
    }

    Process {
        id: query
        property bool didStart: false
        command: ["hyprctl", "-j", "monitors", "all"]
        onStarted: didStart = true
        onRunningChanged: {
            if (!running && !didStart) {
                chooser.queryError = "Could not run hyprctl";
                chooser.loading = false;
            }
        }
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text);
                    if (!Array.isArray(data))
                        throw new Error("Expected a list of monitors");
                    if (!data.length)
                        chooser.queryError = "No displays found";
                    chooser.outputs = data;
                    const current = chooser.options.findIndex(option => option.flag === chooser.currentFlag);
                    chooser.currentIndex = Math.max(0, current);
                } catch (error) {
                    chooser.queryError = "Could not read Hyprland displays";
                    console.warn("Monitor layout:", error);
                }
                chooser.loading = false;
            }
        }
        onExited: code => {
            if (code !== 0) {
                chooser.queryError = "Could not read Hyprland displays";
                chooser.loading = false;
            }
        }
    }

    Process {
        id: applier
        property int lastExitCode: 0
        property bool didStart: false
        stderr: StdioCollector { id: applyErrors }
        onStarted: didStart = true
        onRunningChanged: {
            if (!running && !didStart)
                lastExitCode = -1;
        }
        onExited: code => {
            lastExitCode = code;
            if (code === 0)
                chooser.visible = false;
        }
    }

    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.menu.backdrop
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-monitor-layout"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function close(): void {
        if (!applier.running)
            visible = false;
    }

    MouseArea {
        anchors.fill: parent
        onClicked: chooser.close()
    }

    Item {
        id: keys
        focus: true
        Keys.onEscapePressed: chooser.close()
        Keys.onLeftPressed: chooser.move(-1)
        Keys.onRightPressed: chooser.move(1)
        Keys.onUpPressed: chooser.move(-1)
        Keys.onDownPressed: chooser.move(1)
        Keys.onTabPressed: chooser.move(1)
        Keys.onBacktabPressed: chooser.move(-1)
        Keys.onReturnPressed: chooser.activate(chooser.currentIndex)
        Keys.onEnterPressed: chooser.activate(chooser.currentIndex)
        Keys.onPressed: event => {
            if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                return;
            event.accepted = chooser.activateKey(event.nativeScanCode);
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(column.implicitWidth + 2 * Theme.menu.padding, chooser.width - 32)
        height: column.implicitHeight + 2 * Theme.menu.padding
        color: Theme.menu.background
        radius: Theme.menu.cornerRadius
        border.color: Theme.menu.border

        MouseArea { anchors.fill: parent }

        Column {
            id: column
            anchors { fill: parent; margins: Theme.menu.padding }
            spacing: 18

            Item {
                width: parent.width
                height: title.implicitHeight

                Text {
                    id: title
                    text: "Display layout"
                    color: Theme.menu.foreground
                    font.family: Theme.menu.fontFamily
                    font.pixelSize: Theme.menu.fontPixelSize
                    font.bold: true
                }

                Text {
                    anchors { right: parent.right; left: title.right; leftMargin: 24; baseline: title.baseline }
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideLeft
                    text: chooser.errorMessage || (applier.running ? "Applying…" : chooser.loading ? "Detecting displays…" : "")
                    color: chooser.errorMessage ? Theme.palette.red : Theme.menu.muted
                    font.family: Theme.menu.fontFamily
                    font.pixelSize: 13
                }
            }

            Row {
                spacing: Theme.menu.powerButtonSpacing

                Repeater {
                    model: chooser.options

                    Rectangle {
                        id: option
                        required property var modelData
                        required property int index
                        readonly property bool usable: chooser.available(index)
                        readonly property bool selected: index === chooser.currentIndex && usable
                        readonly property bool active: modelData.flag === chooser.currentFlag

                        width: 190
                        height: 150
                        radius: Theme.menu.powerButtonRadius
                        color: selected || (mouse.containsMouse && usable) ? Theme.menu.selected : Theme.menu.powerButtonBackground
                        border.color: selected ? Theme.menu.matchForeground : "transparent"
                        border.width: 2
                        opacity: usable || chooser.loading ? 1 : 0.4

                        Text {
                            anchors { top: parent.top; right: parent.right; margins: 10 }
                            text: option.modelData.key
                            color: Theme.menu.muted
                            font.family: Theme.menu.fontFamily
                            font.pixelSize: 13
                        }

                        // Diagram: two screens; lit screens are enabled, the primary is accented.
                        Row {
                            id: diagram
                            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 30 }
                            spacing: option.modelData.flag === "--duplicate" ? -38 : 6

                            Repeater {
                                model: 2

                                Rectangle {
                                    id: monitorPreview
                                    required property int index
                                    readonly property int primary: option.modelData.primary
                                    readonly property bool lit: primary < 0 || primary === index
                                    width: 64
                                    height: 40
                                    radius: 4
                                    color: !lit ? "transparent"
                                        : primary === index || (primary < 0 && index === 0) ? Theme.palette.accent
                                        : Theme.palette.lavender
                                    border.color: lit ? Theme.menu.powerButtonBackground : Theme.palette.overlay0
                                    border.width: 1
                                    y: option.modelData.flag === "--duplicate" ? index * 8 : 0

                                    Text {
                                        anchors.centerIn: parent
                                        text: monitorPreview.index + 1
                                        color: parent.lit ? Theme.palette.crust : Theme.palette.overlay0
                                        font.family: Theme.menu.fontFamily
                                        font.pixelSize: 13
                                        font.bold: true
                                    }
                                }
                            }
                        }

                        Column {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 }
                            spacing: 4

                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: option.modelData.label
                                color: option.active ? Theme.palette.green : Theme.menu.foreground
                                font.family: Theme.menu.fontFamily
                                font.pixelSize: 15
                            }

                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideMiddle
                                color: Theme.menu.muted
                                font.family: Theme.menu.fontFamily
                                font.pixelSize: 12
                                text: {
                                    const first = chooser.firstOutput?.name ?? "";
                                    const second = chooser.secondOutput?.name ?? "";
                                    if (chooser.loading)
                                        return " ";
                                    if (!option.usable)
                                        return "Needs two displays";
                                    switch (option.modelData.flag) {
                                    case "--first": return first;
                                    case "--second": return second;
                                    case "--extend": return first + " + " + second;
                                    default: return first + " = " + second;
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: option.usable ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: chooser.activate(option.index)
                        }
                    }
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                visible: chooser.outputs.length > 2
                color: Theme.palette.peach
                font.family: Theme.menu.fontFamily
                font.pixelSize: 12
                text: chooser.outputs.length + " displays connected. Only two are supported, and Extend may use a different second display."
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                visible: !chooser.loading && chooser.outputs.length > 0
                color: Theme.menu.muted
                font.family: Theme.menu.fontFamily
                font.pixelSize: 12
                text: [chooser.firstOutput, chooser.secondOutput]
                    .filter(Boolean)
                    .map((output, index) => (index + 1) + ": " + output.name + " · " + ([output.make, output.model].filter(part => part && part !== "Unknown").join(" ") || output.description))
                    .join("    ")
            }
        }
    }
}
