pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell, Hyprland with Lua config, and hyprctl (hyprland)
  - Optional: pavucontrol for the audio mixer
  - Optional: notify-send (libnotify) for the Compose-key reminder
  - Optional: nmcli (networkmanager) for toggling Wi-Fi
  - Optional: nm-connection-editor and NetworkManager for editing connections
  - systemctl (systemd) for power actions
*/

import QtQuick
import qs
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower

// Quickshell selects a concrete window backend at runtime.
PanelWindow { // qmllint disable uncreatable-type
    id: bar

    signal appsRequested()
    signal powerRequested()

    required property bool primary
    required property date now
    required property SystemStatus status

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property var workspace: monitor?.activeWorkspace
    readonly property string reportedLayout: workspace?.lastIpcObject.tiledLayout ?? ""
    property string layout: reportedLayout || "dwindle"
    readonly property bool compact: width < Theme.bar.compactWidth
    readonly property list<string> layouts: ["dwindle", "master", "scrolling"]

    function cycleLayout(steps: int): void {
        if (!reportedLayout || layoutChange.running)
            return;

        const index = layouts.indexOf(reportedLayout);
        const next = layouts[(index + steps + layouts.length) % layouts.length];
        layoutChange.exec(["hyprctl", "eval", 'hl.workspace_rule({ workspace = "' + workspace.id + '", layout = "' + next + '" })']);
    }

    anchors.left: true
    anchors.right: true
    anchors.top: true
    implicitHeight: Theme.bar.height
    color: Theme.bar.background

    // Keep the last icon while Hyprland populates the new workspace's layout.
    onReportedLayoutChanged: {
        if (reportedLayout)
            layout = reportedLayout;
    }

    Process {
        id: layoutChange
        onExited: Hyprland.refreshWorkspaces()
    }

    Row {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.bar.spacing

        Pill {
            id: clock
            text: "󰥔 " + Qt.formatDateTime(bar.now, Theme.bar.clockFormat)
            help: "Left click: Month calendar\nRight click: Year calendar\nCalendar: Arrows to browse · T for today · Y for year"
            onPressedButton: button => {
                if (button === Qt.LeftButton || button === Qt.RightButton)
                    calendar.toggle(button === Qt.RightButton);
            }
        }

        Pill {
            contentWidth: Theme.bar.layoutIconSize
            help: bar.layout + " · Click or scroll to cycle layouts"
            onPressedButton: button => {
                if (button === Qt.LeftButton || button === Qt.RightButton)
                    bar.cycleLayout(button === Qt.LeftButton ? 1 : -1);
            }
            onScrolled: steps => bar.cycleLayout(steps)

            LayoutIcon {
                anchors.centerIn: parent
                layout: bar.layout
            }
        }

        Pill {
            visible: bar.status.submap !== ""
            text: bar.status.submap
        }
    }

    CalendarPopup {
        id: calendar
        now: bar.now
        anchor.item: clock
        anchor.rect.height: clock.height + Theme.calendar.popupGap
    }

    Workspaces {
        anchors.centerIn: parent
        monitor: bar.monitor
        primary: bar.primary
    }

    Loader {
        anchors.right: parent.right
        anchors.rightMargin: Theme.bar.rightMargin
        anchors.verticalCenter: parent.verticalCenter
        active: bar.primary

        sourceComponent: Row {
            spacing: Theme.bar.spacing

            Tray {}

            Pill {
                readonly property var icons: ["", "", "󰕾", ""]
                readonly property bool headphones: /head(phone|set)|bluez_output/i.test(
                    bar.status.audioPort + " " + bar.status.sinkName)
                readonly property string icon: bar.status.sink?.muted ? "󰖁"
                                              : headphones ? "" : icons[Math.min(3, Math.floor(bar.status.volume / 25))]
                visible: bar.status.sink != null
                text: icon + " " + bar.status.volume + "%" + (bar.status.source?.muted ? " (󰍭)" : "")
                foreground: Theme.bar.volume
                help: "Left click: Mute output\nMiddle click: Audio mixer\nRight click: Mute microphone\nScroll: Adjust volume"
                onPressedButton: button => {
                    if (button === Qt.LeftButton && bar.status.sink)
                        bar.status.sink.muted = !bar.status.sink.muted;
                    else if (button === Qt.MiddleButton)
                        Quickshell.execDetached(["pavucontrol"]);
                    else if (button === Qt.RightButton && bar.status.source)
                        bar.status.source.muted = !bar.status.source.muted;
                }
                onScrolled: steps => {
                    if (bar.status.sink) {
                        bar.status.sink.muted = false;
                        bar.status.sink.volume = Math.max(0, bar.status.sink.volume + steps * Theme.bar.volumeScrollStep);
                    }
                }
            }

            Pill {
                readonly property var icons: ["", "", "", "", "", "", "", "", ""]
                visible: bar.status.brightness >= 0
                text: (icons[Math.min(8, Math.floor(bar.status.brightness * 9 / 100))] ?? "") + " " + bar.status.brightness + "%"
                foreground: Theme.bar.brightness
                help: "Scroll: Adjust brightness"
                onScrolled: steps => bar.status.adjustBrightness(steps)
            }

            Pill {
                text: " " + (bar.status.keyboardLayout || "–")
                foreground: Theme.bar.keyboard
                help: "Left click: Switch keyboard layout\nRight click: Compose-key reminder"
                onPressedButton: button => {
                    if (button === Qt.LeftButton)
                        bar.status.switchKeyboard();
                    else if (button === Qt.RightButton)
                        Quickshell.execDetached(["notify-send", "Compose key", "Use Caps Lock as the Compose key."]);
                }
            }

            Pill {
                readonly property string icon: bar.status.networkKind === "wired" ? "󰣺"
                                              : bar.status.networkKind === "wireless" ? "󰤨" : "󰣼"
                text: icon + (!bar.compact && bar.status.networkLabel ? " " + bar.status.networkLabel : "")
                foreground: Theme.bar.network
                help: (bar.status.networkLabel || "Disconnected") + "\nLeft click: Toggle Wi-Fi\nRight click: Edit connections"
                onPressedButton: button => {
                    if (button === Qt.LeftButton)
                        Quickshell.execDetached(["sh", "-c", 'case "$(LC_ALL=C nmcli radio wifi)" in enabled) nmcli radio wifi off ;; disabled) nmcli radio wifi on ;; esac']);
                    else if (button === Qt.RightButton)
                        Quickshell.execDetached(["nm-connection-editor"]);
                }
            }

            Pill {
                text: "󰍛 " + (bar.status.memoryGiB < 0 ? "N/A" : bar.status.memoryGiB.toFixed(2) + " GiB"
                              + (bar.compact ? "" : " (" + bar.status.memoryPercent + "%)"))
                foreground: Theme.bar.memory
                help: "Memory · Click to open the system monitor"
                onPressedButton: button => {
                    if (button === Qt.LeftButton)
                        bar.status.openSystemMonitor();
                }
            }

            Pill {
                text: " " + (isNaN(bar.status.temperature) ? "N/A" : Math.round(bar.status.temperature) + "°C")
                foreground: bar.status.temperature >= Theme.bar.temperatureWarning ? Theme.bar.temperatureHot : Theme.bar.temperature
                help: "Temperature · Click to open the system monitor"
                onPressedButton: button => {
                    if (button === Qt.LeftButton)
                        bar.status.openSystemMonitor();
                }
            }

            Pill {
                readonly property var icons: ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
                readonly property string icon: bar.status.battery?.state === UPowerDeviceState.Charging ? "󰂄"
                                               : icons[bar.status.charge >= 95 ? 10 : Math.max(0, Math.ceil(bar.status.charge / 10) - 1)]
                visible: bar.status.charge >= 0
                text: icon + " " + bar.status.charge + "%"
                foreground: Theme.bar.battery
                help: "Battery"
            }

            Pill {
                text: "󰐥"
                padding: Theme.bar.powerPadding
                foreground: Theme.bar.power
                help: "Left click: Power menu\nRight click: Application launcher"
                onPressedButton: button => {
                    if (button === Qt.LeftButton)
                        bar.powerRequested();
                    else if (button === Qt.RightButton)
                        bar.appsRequested();
                }
            }
        }
    }
}
