//@ pragma UseQApplication

import QtQuick
import Quickshell

ShellRoot {
    id: root

    // Prefer the external display, as in the Waybar launcher.
    readonly property var primaryScreen: Quickshell.screens.find(screen => !/^(eDP|LVDS|DSI)/.test(screen.name))
                                          ?? Quickshell.screens[0]

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    SystemStatus {
        id: systemStatus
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
