//@ pragma UseQApplication

/*
System Requirements:
  - Quickshell with Qt 6 Wayland support (qt6-wayland)
  - Hyprland for workspace and keyboard integration
  - A session D-Bus connection for notifications and system tray integration
  - Maple Mono NF for the bar/calendar and BlexMono Nerd Font Mono for notifications
  - notify-send (libnotify) for the volume, brightness, and Compose-key notifications
  - Optional: this repo's monitor-layout script for primary-output selection
*/

import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    readonly property var primaryScreen: {
        const screens = Quickshell.screens;
        const preferred = primaryOutput.text().trim();
        const first = screens.find(screen => /^(eDP|LVDS|DSI)/.test(screen.name)) ?? screens[0];
        return screens.find(screen => screen.name === preferred) ?? first;
    }

    FileView {
        id: primaryOutput
        path: {
            const runtime = Quickshell.env("XDG_RUNTIME_DIR");
            const instance = Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE");
            return runtime && instance ? runtime + "/hypr/" + instance + "/monitor-layout-primary" : "";
        }
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    SystemStatus {
        id: systemStatus
    }

    Notifications {
        fallbackScreen: root.primaryScreen
    }

    Variants {
        model: Quickshell.screens

        Bar {
            required property ShellScreen modelData
            screen: modelData
            primary: modelData === root.primaryScreen
            now: clock.date
            status: systemStatus
        }
    }
}
