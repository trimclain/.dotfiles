pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell with Qt 6 Wayland support (qt6-wayland)
  - bash, coreutils, and findutils for the wallpaper helper script
  - Optional: qt6-imageformats for WebP wallpapers
*/

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs

Scope {
    id: root

    required property ShellScreen menuScreen
    property string current: ""
    property var paths: []

    function imageUrl(path: string): string {
        return path ? "file://" + path.split("/").map(part => encodeURIComponent(part)).join("/") : "";
    }

    function select(path: string): void {
        if (!path || save.running)
            return;
        save.command = ["bash", "wallpaper", "save", path];
        save.running = true;
    }

    function refresh(action: string): void {
        scan.action = action;
        scan.running = true;
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void {
            if (picker.visible)
                picker.visible = false;
            else
                root.refresh("open");
        }
        function random(): void { root.refresh("random"); }
        function current(): string { return root.current; }
    }

    Process {
        id: scan
        property string action: "restore"
        workingDirectory: Quickshell.shellDir
        command: ["bash", "wallpaper", "list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const [saved, ...files] = text.split("\0");
                root.paths = files.filter(Boolean);
                if (scan.action === "open") {
                    picker.open(root.menuScreen);
                } else if (scan.action === "random") {
                    const choices = root.paths.filter(path => path !== root.current);
                    root.select(choices[Math.floor(Math.random() * choices.length)] ?? root.paths[0] ?? "");
                } else if (saved) {
                    root.current = saved;
                } else if (root.paths.length) {
                    root.select(root.paths[0]);
                }
            }
        }
    }

    Process {
        id: save
        workingDirectory: Quickshell.shellDir
        onExited: code => {
            if (code === 0) {
                root.current = command[3];
                picker.visible = false;
            } else {
                picker.pending = "";
                picker.errorMessage = "Could not save wallpaper";
                console.warn("Could not save wallpaper", command[3]);
            }
        }
    }

    WallpaperPicker {
        id: picker
        wallpaper: root
    }

    Variants {
        model: Quickshell.screens

        // Quickshell selects a concrete window backend at runtime.
        PanelWindow { // qmllint disable uncreatable-type
            required property ShellScreen modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "quickshell-wallpaper"
            mask: Region {}
            color: Theme.palette.base

            Image {
                anchors.fill: parent
                source: root.imageUrl(root.current)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                retainWhileLoading: true
                cache: false
            }
        }
    }
}
