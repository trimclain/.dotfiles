pragma Singleton

/*
System Requirements:
  - Quickshell and Qt Quick (qt6-declarative)
  - Maple Mono NF for the configured font and Nerd Font glyphs
*/

import QtQuick
import Quickshell

Singleton {
    readonly property string fontFamily: "Maple Mono NF"

    // Catppuccin Mocha Palette
    readonly property color background: "#11111b"
    readonly property color surface: "#1e1e2e"
    readonly property color foreground: "#cdd6f4"
    readonly property color mutedForeground: "#a6adc8"
    readonly property color dimForeground: "#6c7086"
    readonly property color border: "#45475a"
    readonly property color accent: "#7287fd"  // imposter from latte palette

    readonly property color workspaceDim: "#313244"
    readonly property color workspaceUrgent: "#f38ba8"

    readonly property color volume: "#f38ba8"
    readonly property color brightness: "#fab387"
    readonly property color keyboard: "#f9e2af"
    readonly property color network: "#a6e3a1"
    readonly property color memory: "#89dceb"
    readonly property color temperature: "#89b4fa"
    readonly property color temperatureHot: "#ff0000"
    readonly property color battery: "#b4befe"
    readonly property color power: "#cba6f7"
}
