pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell with Qt Quick Controls and Qt 6 Wayland support (qt6-wayland)
  - Optional: qt6-imageformats for WebP thumbnails
*/

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import qs

// Quickshell selects a concrete window backend at runtime.
PanelWindow { // qmllint disable uncreatable-type
    id: picker

    required property var wallpaper
    property string pending: ""
    property string errorMessage: ""
    readonly property var matches: {
        if (!visible)
            return [];
        const query = search.text.toLowerCase();
        return wallpaper.paths.filter(path => filename(path).toLowerCase().includes(query));
    }

    function filename(path: string): string {
        return path.slice(path.lastIndexOf("/") + 1);
    }

    function open(target: ShellScreen): void {
        screen = target;
        search.clear();
        visible = true;
        search.forceActiveFocus();
        grid.currentIndex = Math.max(0, matches.indexOf(wallpaper.current));
        grid.forceLayout();
        grid.positionViewAtIndex(grid.currentIndex, GridView.Center);
    }

    function move(delta: int): void {
        grid.currentIndex = Math.max(0, Math.min(matches.length - 1, grid.currentIndex + delta));
    }

    function apply(): void {
        const path = matches[grid.currentIndex];
        if (!path)
            return;
        if (grid.currentItem?.ready)
            wallpaper.select(path);
        else if (!grid.currentItem?.failed)
            pending = path;
    }

    visible: false
    onVisibleChanged: {
        pending = "";
        errorMessage = "";
    }
    color: Theme.menu.backdrop
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-wallpaper-picker"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        onClicked: picker.visible = false
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(1008, picker.screen.width - 32)
        height: Math.min(700, picker.screen.height - 32)
        color: Theme.menu.background
        radius: Theme.menu.cornerRadius
        border.color: Theme.menu.border

        MouseArea { anchors.fill: parent }

        TextInput {
            id: search
            anchors { left: parent.left; right: counter.left; top: parent.top; margins: 24 }
            color: Theme.menu.foreground
            font.family: Theme.menu.fontFamily
            font.pixelSize: Theme.menu.fontPixelSize
            clip: true
            focus: true
            onTextChanged: {
                picker.pending = "";
                grid.currentIndex = 0;
                grid.positionViewAtBeginning();
            }

            Text {
                visible: !search.text
                text: "Search wallpapers…"
                font: search.font
                color: Theme.menu.muted
            }

            Keys.onEscapePressed: picker.visible = false
            Keys.onLeftPressed: picker.move(-1)
            Keys.onRightPressed: picker.move(1)
            Keys.onUpPressed: picker.move(-grid.columns)
            Keys.onDownPressed: picker.move(grid.columns)
            Keys.onReturnPressed: picker.apply()
            Keys.onEnterPressed: picker.apply()
        }

        Text {
            id: counter
            anchors { right: parent.right; top: parent.top; margins: 24 }
            text: picker.errorMessage || (picker.pending ? "Loading…" : (grid.count ? grid.currentIndex + 1 : 0) + " / " + grid.count)
            font: search.font
            color: Theme.menu.muted
        }

        GridView {
            id: grid
            anchors { top: search.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; margins: 18 }
            readonly property int columns: Math.max(1, Math.floor((width - 14) / 230))
            cellWidth: Math.floor((width - 14) / columns)
            cellHeight: Math.round((cellWidth - 16) * 9 / 16) + 46
            model: picker.matches
            onCurrentIndexChanged: {
                picker.pending = "";
                picker.errorMessage = "";
            }
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0

            ScrollBar.vertical: ScrollBar {
                id: wallpaperScrollBar
                width: 8
                minimumSize: 0.04
                policy: ScrollBar.AsNeeded
                focusPolicy: Qt.NoFocus

                contentItem: Rectangle {
                    implicitWidth: 8
                    implicitHeight: 48
                    radius: 4
                    color: wallpaperScrollBar.pressed || wallpaperScrollBar.hovered ? Theme.menu.matchForeground : Theme.menu.muted
                }

                background: Rectangle {
                    radius: 4
                    color: Theme.menu.selected
                }
            }

            delegate: Item {
                id: tile
                required property string modelData
                required property int index
                readonly property bool ready: thumbnail.status === Image.Ready
                readonly property bool failed: thumbnail.status === Image.Error
                onReadyChanged: {
                    if (ready && picker.pending === modelData)
                        picker.wallpaper.select(modelData);
                }
                onFailedChanged: {
                    if (failed && picker.pending === modelData)
                        picker.pending = "";
                }
                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.menu.cornerRadius
                    color: tile.GridView.isCurrentItem || mouse.containsMouse ? Theme.menu.selected : "transparent"
                    border.color: tile.GridView.isCurrentItem ? Theme.menu.matchForeground : "transparent"
                    border.width: 2

                    Image {
                        id: thumbnail
                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 6 }
                        height: parent.height - 36
                        source: picker.wallpaper.imageUrl(tile.modelData)
                        sourceSize: Qt.size(320, 180)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        clip: true
                    }

                    Text {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 8 }
                        text: thumbnail.status === Image.Error ? "Unavailable" : picker.filename(tile.modelData)
                        color: tile.modelData === picker.wallpaper.current ? Theme.palette.green : Theme.menu.foreground
                        font.family: Theme.menu.fontFamily
                        font.pixelSize: 13
                        elide: Text.ElideMiddle
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            grid.currentIndex = tile.index;
                            picker.apply();
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: !grid.count
                text: search.text ? "No matching wallpapers" : "No wallpapers found in ~/personal/media/wallpapers or ~/wallpapers"
                color: Theme.menu.muted
                font: search.font
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
            }
        }
    }
}
