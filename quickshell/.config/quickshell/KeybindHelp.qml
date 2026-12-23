pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell with Qt Quick Controls, Layouts, and Qt 6 Wayland support (qt6-wayland)
  - Hyprland and hyprctl (hyprland) for reading keybindings
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import "KeybindModel.js" as KeybindModel

// Quickshell selects a concrete window backend at runtime.
PanelWindow { // qmllint disable uncreatable-type
    id: help

    property var bindings: []
    property string errorMessage: ""
    readonly property var groups: KeybindModel.groups(bindings, search.text)

    function toggle(target: ShellScreen): void {
        if (visible && screen === target) {
            visible = false;
            return;
        }
        screen = target;
        search.text = "";
        bindings = [];
        errorMessage = "";
        visible = true;
        if (!reader.running)
            reader.running = true;
        search.forceActiveFocus();
    }

    Process {
        id: reader
        command: ["hyprctl", "-j", "binds"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text);
                    if (!Array.isArray(data))
                        throw new Error("Expected a list of bindings");
                    help.bindings = data;
                } catch (error) {
                    help.errorMessage = "Could not read Hyprland keybindings.";
                    console.warn("Keybinding help:", error);
                }
            }
        }
        onExited: code => {
            if (code !== 0)
                help.errorMessage = "Could not read Hyprland keybindings. Is Hyprland running?";
        }
    }

    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-keybinds"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        color: Theme.menu.backdrop
        MouseArea {
            anchors.fill: parent
            onClicked: help.visible = false
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(1250, parent.width - 32)
        height: Math.min(860, parent.height - 32)
        radius: Theme.menu.cornerRadius
        color: Theme.menu.background
        border.color: Theme.menu.border
        border.width: 1
        MouseArea { anchors.fill: parent }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.menu.padding
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Keybindings"
                    color: Theme.menu.foreground
                    font.family: Theme.menu.fontFamily
                    font.pixelSize: 22
                    Layout.fillWidth: true
                }
                Text {
                    text: "Esc to close"
                    color: Theme.menu.muted
                    font.family: Theme.menu.fontFamily
                    font.pixelSize: Theme.menu.fontPixelSize
                }
            }

            TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: "Search actions, keys, or groups…"
                color: Theme.menu.foreground
                placeholderTextColor: Theme.menu.muted
                selectionColor: Theme.menu.selected
                font.family: Theme.menu.fontFamily
                font.pixelSize: Theme.menu.fontPixelSize
                background: Rectangle {
                    color: Theme.menu.background
                    radius: Theme.menu.searchCornerRadius
                    border.color: search.activeFocus ? Theme.menu.foreground : Theme.menu.border
                }
                Keys.onEscapePressed: help.visible = false
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_PageDown) {
                        scroll.viewport.contentY = Math.min(
                            Math.max(0, scroll.viewport.contentHeight - scroll.availableHeight),
                            scroll.viewport.contentY + scroll.availableHeight);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_PageUp) {
                        scroll.viewport.contentY = Math.max(
                            0, scroll.viewport.contentY - scroll.availableHeight);
                        event.accepted = true;
                    }
                }
                onTextChanged: scroll.viewport.contentY = 0
            }

            Text {
                Layout.fillWidth: true
                visible: !!help.errorMessage || !help.groups.length
                text: help.errorMessage || (reader.running ? "Loading keybindings…" : "No matching keybindings")
                color: Theme.menu.muted
                font.family: Theme.menu.fontFamily
                font.pixelSize: Theme.menu.fontPixelSize
                wrapMode: Text.Wrap
            }

            ScrollView {
                id: scroll
                readonly property Flickable viewport: contentItem as Flickable
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                GridLayout {
                    width: scroll.availableWidth
                    columns: width >= 1050 ? 3 : width >= 680 ? 2 : 1
                    columnSpacing: 24
                    rowSpacing: 24

                    Repeater {
                        model: help.groups
                        ColumnLayout {
                            id: bindingGroup
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            Layout.preferredWidth: 1
                            spacing: 8
                            Text {
                                Layout.fillWidth: true
                                text: bindingGroup.modelData.title
                                textFormat: Text.PlainText
                                color: Theme.menu.matchForeground
                                font.family: Theme.menu.fontFamily
                                font.pixelSize: Theme.menu.fontPixelSize
                                font.bold: true
                                wrapMode: Text.Wrap
                            }
                            Repeater {
                                model: bindingGroup.modelData.rows
                                ColumnLayout {
                                    id: bindingRow
                                    required property var modelData
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text {
                                        Layout.fillWidth: true
                                        text: bindingRow.modelData.shortcuts.join(" / ")
                                        textFormat: Text.PlainText
                                        color: Theme.menu.foreground
                                        font.family: Theme.menu.fontFamily
                                        font.pixelSize: 14
                                        wrapMode: Text.Wrap
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: bindingRow.modelData.label
                                        textFormat: Text.PlainText
                                        color: Theme.menu.muted
                                        font.family: Theme.menu.fontFamily
                                        font.pixelSize: 14
                                        wrapMode: Text.Wrap
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
