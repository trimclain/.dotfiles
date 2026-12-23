pragma ComponentBehavior: Bound

//@ pragma UseQApplication

/*
System Requirements:
  - Quickshell with Qt Quick Controls, Layouts, and Qt 6 Wayland support (qt6-wayland)
  - Hyprland for workspace and keyboard integration
  - A session D-Bus connection for notifications and system tray integration
  - Preferred fonts: Maple Mono NF, BlexMono Nerd Font Mono, and GeistMono Nerd Font Mono
    (optional; Theme.qml selects installed fallbacks)
  - Feature dependencies for audio, backlight, network, and power controls: see README.md
  - notify-send (libnotify) for the volume, brightness, and Compose-key notifications
  - Optional: this repo's monitor-layout script for primary-output selection
    and the display layout chooser
*/

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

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

    DesktopMenu {
        id: desktopMenu
    }

    KeybindHelp {
        id: keybindHelp
    }

    IpcHandler {
        target: "keybinds"
        function toggle(): void {
            desktopMenu.visible = false;
            keybindHelp.toggle(root.menuScreen());
        }
    }

    MonitorLayout {
        id: monitorLayout
    }

    IpcHandler {
        target: "monitors"
        function toggle(): void {
            desktopMenu.visible = false;
            monitorLayout.toggle(root.menuScreen());
        }
    }

    Wallpaper {
        menuScreen: root.menuScreen()
    }

    IpcHandler {
        target: "launcher"
        function toggleApps(): void {
            desktopMenu.toggle(false, root.menuScreen(), false);
        }
        function togglePower(): void {
            desktopMenu.toggle(true, root.menuScreen(), true);
        }
        function usageStats(): string {
            return JSON.stringify({
                path: Quickshell.statePath("launcher-usage.json"),
                counts: desktopMenu.usageCounts
            });
        }
    }

    function menuScreen(): ShellScreen {
        return Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name)
            ?? root.primaryScreen;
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
            onAppsRequested: desktopMenu.toggle(false, screen, false)
            onPowerRequested: desktopMenu.toggle(true, screen, false)
        }
    }
}
