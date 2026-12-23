pragma ComponentBehavior: Bound

//@ pragma UseQApplication

/*
System Requirements:
  Required:
    - quickshell (qs) — shell runtime; Qt dependencies are installed with it.
    - hyprland (hyprctl) — compositor and workspace/keyboard integration.
  Additional feature packages are listed in the files that use them.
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
