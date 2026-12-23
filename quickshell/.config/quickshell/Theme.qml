pragma ComponentBehavior: Bound
pragma Singleton

/*
System Requirements (the listed fonts are preferred, with fallbacks below):
  - Quickshell and Qt Quick (qt6-declarative)
  - Maple Mono NF for the bar and calendar fonts and Nerd Font glyphs
  - GeistMono Nerd Font Mono (Nerd Fonts: GeistMono) for launcher and power-menu text
  - BlexMono Nerd Font Mono (Nerd Fonts: IBMPlexMono) for notifications
*/

import QtQuick
import Quickshell

Singleton {
    id: theme

    // Resolve families explicitly: QML's font.family accepts a single family.
    // Reload Quickshell after installing fonts to refresh this list.
    readonly property var normalizedFontFamilies: Qt.fontFamilies().map(family => family.toLowerCase())

    function selectFont(candidates: var): string {
        return candidates.find(family => normalizedFontFamilies.includes(family.toLowerCase())) ?? "monospace";
    }

    property alias fonts: fontsSettings

    QtObject {
        id: fontsSettings
        // Prefer another Nerd Font before falling back to ordinary text fonts.
        readonly property list<string> fallbacks: [
            "Maple Mono NF", "GeistMono Nerd Font Mono", "BlexMono Nerd Font Mono",
            "JetBrainsMono Nerd Font Mono", "Noto Sans Mono", "DejaVu Sans Mono",
            "Liberation Mono"
        ]
        readonly property list<string> bar: ["Maple Mono NF", ...fallbacks]
        readonly property list<string> menu: ["GeistMono Nerd Font Mono", ...fallbacks]
        readonly property list<string> notifications: ["BlexMono Nerd Font Mono", ...fallbacks]
    }

    // Shared Catppuccin Mocha colors, with the existing Latte accent.
    property alias palette: paletteSettings

    QtObject {
        id: paletteSettings
        readonly property color crust: "#11111b"
        readonly property color base: "#1e1e2e"
        readonly property color surface0: "#313244"
        readonly property color surface1: "#45475a"
        readonly property color overlay0: "#6c7086"
        readonly property color subtext0: "#a6adc8"
        readonly property color text: "#cdd6f4"
        readonly property color red: "#f38ba8"
        readonly property color peach: "#fab387"
        readonly property color yellow: "#f9e2af"
        readonly property color green: "#a6e3a1"
        readonly property color blue: "#89b4fa"
        readonly property color lavender: "#b4befe"
        readonly property color mauve: "#cba6f7"
        readonly property color accent: "#7287fd"
        readonly property color danger: "#ff0000"
    }

    // Dimensions are logical pixels; delays are milliseconds.
    property alias bar: barSettings

    QtObject {
        id: barSettings
        readonly property color background: theme.palette.crust
        readonly property color surface: theme.palette.base
        readonly property color foreground: theme.palette.text
        readonly property color border: theme.palette.surface1
        readonly property color accent: theme.palette.accent
        readonly property color workspaceDim: theme.palette.surface0
        readonly property color workspaceUrgent: theme.palette.red
        readonly property color volume: theme.palette.red
        readonly property color brightness: theme.palette.peach
        readonly property color keyboard: theme.palette.yellow
        readonly property color network: theme.palette.green
        readonly property color memory: theme.palette.blue
        readonly property color temperature: theme.palette.blue
        readonly property color temperatureHot: theme.palette.danger
        readonly property color battery: theme.palette.lavender
        readonly property color power: theme.palette.mauve

        readonly property string fontFamily: theme.selectFont(theme.fonts.bar)
        readonly property int fontPixelSize: 13
        readonly property real letterSpacing: 0.2
        readonly property int height: 32
        readonly property int spacing: 5
        readonly property int rightMargin: 3
        readonly property int compactWidth: 1920
        readonly property string clockFormat: "ddd, MMM dd HH:mm"
        readonly property real temperatureWarning: 90  // Degrees Celsius.
        readonly property real volumeScrollStep: 0.05  // Fraction of full volume.
        readonly property int brightnessScrollStep: 10  // Percentage points.

        readonly property int pillHeight: 24
        readonly property int pillPadding: 8
        readonly property real pillCornerRadius: pillHeight / 2
        readonly property int powerPadding: 10
        readonly property int workspaceSize: 24
        readonly property real workspaceCornerRadius: workspaceSize / 2
        readonly property int workspaceSpacing: 2
        readonly property int trayPadding: 10
        readonly property int trayIconSize: 14
        readonly property int traySpacing: 5
        readonly property int layoutIconSize: 14
        readonly property int layoutIconCornerRadius: 1
        readonly property real layoutSideOpacity: 0.55

        readonly property int tooltipDelay: 700
        readonly property int tooltipGap: 8
        readonly property int tooltipMaximumWidth: 300  // Text width.
        readonly property int tooltipHorizontalPadding: 10
        readonly property int tooltipVerticalPadding: 7
        readonly property int tooltipScreenMargin: 4
        readonly property int tooltipCornerRadius: 8
        readonly property int tooltipFrameWidth: 1
        readonly property color tooltipBackground: surface
        readonly property color tooltipForeground: foreground
        readonly property color tooltipBorder: border
    }

    property alias calendar: calendarSettings

    QtObject {
        id: calendarSettings
        readonly property color background: theme.palette.base
        readonly property color foreground: theme.palette.text
        readonly property color weekdayForeground: theme.palette.subtext0
        readonly property color outsideMonthForeground: theme.palette.overlay0
        readonly property color todayBackground: theme.palette.accent
        readonly property color todayForeground: theme.palette.crust
        readonly property color hoverBackground: theme.palette.surface0
        readonly property color selectedBackground: theme.palette.surface1
        readonly property string fontFamily: theme.bar.fontFamily

        // Qt weekday indices: Sunday = 0, Monday = 1, ..., Saturday = 6.
        readonly property int firstDayOfWeek: Qt.locale().firstDayOfWeek % 7
        readonly property int monthPopupWidth: 360
        readonly property int yearPopupWidth: 760
        readonly property int popupPadding: 18
        readonly property int cornerRadius: 12
        readonly property int popupGap: 4
        readonly property int yearColumns: 3
        readonly property int columnSpacing: 18
        readonly property int rowSpacing: 12
        readonly property int monthSpacing: 4
        readonly property int dayCellHeight: 34
        readonly property int dayCornerRadius: 5
    }

    property alias menu: menuSettings

    QtObject {
        id: menuSettings
        readonly property color background: theme.bar.background
        readonly property color foreground: theme.palette.text
        readonly property color muted: theme.palette.subtext0
        readonly property color selected: theme.palette.surface0
        readonly property color matchForeground: theme.palette.lavender
        readonly property color border: theme.palette.accent
        readonly property color backdrop: "#60000000"
        readonly property string fontFamily: theme.selectFont(theme.fonts.menu)
        readonly property int fontPixelSize: 16
        readonly property int width: 450
        readonly property int padding: 24
        readonly property int rowHeight: 44
        readonly property int visibleRows: 7
        readonly property int cornerRadius: 10
        readonly property int powerWidth: 480
        readonly property int powerButtonHeight: 128
        readonly property int powerButtonSpacing: 12
        readonly property int powerButtonRadius: 12
        readonly property int powerIconSize: 30
        readonly property color powerButtonBackground: theme.palette.base
        readonly property color suspendColor: theme.palette.lavender
        readonly property color rebootColor: theme.palette.peach
        readonly property color shutdownColor: theme.palette.red
        // Search field matches the rofi input bar.
        readonly property string searchFontFamily: fontFamily
        readonly property color searchForeground: foreground
        readonly property color searchIconForeground: background
        readonly property int searchHeight: 38
        readonly property int searchSpacing: 4
        readonly property int searchCornerRadius: 8
        // Executable and arguments used for Terminal=true desktop entries.
        readonly property list<string> terminalCommand: [Quickshell.env("TERMINAL") || "kitty", "-e"]
    }

    // Notification settings match dunst/.config/dunst/dunstrc.
    property alias notifications: notificationsSettings

    QtObject {
        id: notificationsSettings
        readonly property color background: "#15181A"
        readonly property color foreground: "#FFFFFF"
        readonly property color border: "#9399b2"
        readonly property color criticalBorder: "#900000"
        readonly property color link: foreground
        readonly property string fontFamily: theme.selectFont(theme.fonts.notifications)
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
