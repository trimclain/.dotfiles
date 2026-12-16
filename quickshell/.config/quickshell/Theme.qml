pragma Singleton

/*
System Requirements:
  - Quickshell and Qt Quick (qt6-declarative)
  - Maple Mono NF for the bar and calendar fonts and Nerd Font glyphs
  - BlexMono Nerd Font Mono (Nerd Fonts: IBMPlexMono) for notifications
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

    // Notification settings match dunst/.config/dunst/dunstrc.
    readonly property QtObject notifications: QtObject {
        readonly property color background: "#15181A"
        readonly property color foreground: "#FFFFFF"
        readonly property color border: "#9399b2"
        readonly property color criticalBorder: "#900000"
        readonly property color link: foreground
        readonly property string fontFamily: "BlexMono Nerd Font Mono"
        readonly property real fontPointSize: 12
        readonly property int textAlignment: Qt.AlignHCenter
        readonly property bool boldSummary: true

        // Content limits exclude the frame; all dimensions are logical pixels.
        readonly property int maximumWidth: 400
        readonly property int maximumHeight: 300
        readonly property int horizontalPadding: 10
        readonly property int verticalPadding: 10
        readonly property int frameWidth: 2
        readonly property int cornerRadius: 10
        readonly property int gap: 5
        readonly property int contentSpacing: 10
        readonly property int corner: Qt.TopRightCorner
        readonly property int offsetX: 10
        readonly property int offsetY: 40
        readonly property int screenMargin: 10  // Opposite edges of the screen.
        readonly property int iconSpacing: 10
        readonly property bool showIcons: true
        readonly property int minimumIconSize: 32
        readonly property int maximumIconSize: 128

        readonly property bool showProgress: true
        readonly property int progressMinimumWidth: 50
        readonly property int progressMaximumWidth: 400
        readonly property int progressHeight: 10
        readonly property int progressFrameWidth: 1
        readonly property int progressCornerRadius: 5
        readonly property color progressBackground: background
        readonly property color progressForeground: foreground
        readonly property color progressBorder: foreground

        readonly property int actionSpacing: 5
        readonly property int actionHorizontalPadding: 10
        readonly property int actionVerticalPadding: 6
        readonly property int actionCornerRadius: 5
        readonly property int actionFrameWidth: 1
        readonly property color actionBackground: background
        readonly property color actionForeground: foreground
        readonly property color actionHoverBackground: foreground
        readonly property color actionHoverForeground: background

        // Timeouts are milliseconds; zero keeps a notification visible.
        // Explicit timeouts from applications take precedence.
        readonly property int defaultTimeout: 10000
        readonly property int criticalTimeout: 0
        readonly property bool pauseOnHover: false
        readonly property bool followMouse: true
        readonly property bool sortByUrgency: true
        readonly property bool stackDuplicates: true
        readonly property bool showDuplicateCount: true
        readonly property bool showActionIndicator: true
        readonly property bool keepOnReload: true
        readonly property bool closeResidentAfterAction: true
        readonly property int actionMouseButtons: Qt.LeftButton | Qt.MiddleButton
        readonly property int dismissAllMouseButtons: Qt.RightButton
    }
}
