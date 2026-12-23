/*
System Requirements:
  Required for the corresponding feature:
    - brightnessctl — backlight status and controls.
    - pipewire and wireplumber — audio status and controls.
  Optional:
    - libpulse (pactl) and a PulseAudio-compatible server, e.g. pipewire-pulse
      — port/headphone detection; PipeWire volume works without them.
    - networkmanager (nmcli) — connection names/events; falls back to
      ip-based updates and address labels.
    - upower — battery status; no battery data without it.
    - kitty, or ${TERMINAL}'s package — system-monitor action needs a terminal.
    - btop or htop — preferred system monitors; falls back to top from base.
*/

import QtQuick
import qs
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

Scope {
    id: status

    readonly property var sink: Pipewire.defaultAudioSink?.audio
    readonly property var source: Pipewire.defaultAudioSource?.audio
    readonly property string sinkName: Pipewire.defaultAudioSink?.name ?? ""
    readonly property var battery: UPower.displayDevice
    readonly property int volume: sink ? Math.round(sink.volume * 100) : 0
    readonly property int charge: battery?.isPresent ? Math.round(battery.percentage * 100) : -1
    property int brightness: -1
    property string networkKind: ""
    property string networkLabel: ""
    property string keyboardLayout: ""
    property string submap: ""
    property string audioPort: ""
    property real memoryGiB: -1
    property int memoryPercent: 0
    property real temperature: NaN
    property int pendingBrightness: 0

    onSinkNameChanged: {
        audioPort = "";
        if (sinkName)
            audioPortRefresh.start();
    }

    function adjustBrightness(steps: int): void {
        pendingBrightness += steps * Theme.bar.brightnessScrollStep;
        writeBrightness();
    }

    function writeBrightness(): void {
        if (brightnessChange.running || pendingBrightness === 0)
            return;

        const amount = pendingBrightness;
        pendingBrightness = 0;
        brightnessChange.exec(["brightnessctl", "-q", "-c", "backlight", "set",
                               amount > 0 ? "+" + amount + "%" : -amount + "%-"]);
    }

    function switchKeyboard(): void {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]);
    }

    function openSystemMonitor(): void {
        Quickshell.execDetached(["sh", "-c", "monitor=top; for app in btop htop; do if command -v \"$app\" >/dev/null; then monitor=$app; break; fi; done; exec \"${TERMINAL:-kitty}\" -e \"$monitor\""]);
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource].filter(node => node !== null)
    }

    FileView {
        id: memory
        path: "/proc/meminfo"
        printErrors: false
        onLoaded: {
            const total = Number(text().match(/^MemTotal:\s+(\d+)/m)?.[1]);
            const available = Number(text().match(/^MemAvailable:\s+(\d+)/m)?.[1]);
            status.memoryGiB = total > 0 && available >= 0 ? (total - available) / 1048576 : -1;
            status.memoryPercent = status.memoryGiB < 0 ? 0 : Math.round((total - available) / total * 100);
        }
    }

    FileView {
        id: thermal
        path: "/sys/class/thermal/thermal_zone0/temp"
        printErrors: false
        onLoaded: status.temperature = parseInt(text(), 10) / 1000
    }

    Process {
        id: brightnessRead
        command: ["brightnessctl", "-c", "backlight", "g", "-P"]
        stdout: StdioCollector {
            onStreamFinished: {
                const percent = parseInt(text, 10);
                status.brightness = percent >= 0 && percent <= 100 ? percent : -1;
            }
        }
        onExited: code => {
            if (code !== 0)
                status.brightness = -1;
        }
    }

    Process {
        id: brightnessChange
        onExited: {
            status.writeBrightness();
        }
    }

    Process {
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (/^KERNEL\[.*\]\s+(change|add|remove)\s/.test(line))
                    brightnessRefresh.start();
            }
        }
    }

    Timer {
        id: brightnessRefresh
        interval: 25
        onTriggered: {
            if (brightnessRead.running)
                restart();
            else
                brightnessRead.running = true;
        }
    }

    Process {
        id: network
        property bool refreshPending: false
        command: ["bash", "network-status"]
        workingDirectory: Quickshell.shellDir
        onExited: {
            if (refreshPending) {
                refreshPending = false;
                networkRefresh.start();
            }
        }
        stdout: StdioCollector {
            onStreamFinished: {
                const newline = text.indexOf("\n");
                status.networkKind = newline < 0 ? "" : text.slice(0, newline);
                status.networkLabel = newline < 0 ? "" : text.slice(newline + 1).trim();
            }
        }
    }

    Process {
        id: networkLinkEvents
        command: ["ip", "-4", "-o", "monitor", "link", "address"]
        running: true
        onStarted: networkRefresh.start()
        onExited: networkRetry.start()
        stdout: SplitParser {
            onRead: networkRefresh.start()
        }
    }

    Process {
        id: networkManagerEvents
        command: ["nmcli", "monitor"]
        running: true
        onStarted: networkRefresh.start()
        onExited: networkRetry.start()
        stdout: SplitParser {
            onRead: networkRefresh.start()
        }
    }

    Timer {
        id: networkRefresh
        interval: 50
        onTriggered: {
            if (network.running)
                network.refreshPending = true;
            else
                network.running = true;
        }
    }

    Timer {
        id: networkRetry
        interval: 2000
        onTriggered: {
            networkLinkEvents.running = true;
            networkManagerEvents.running = true;
        }
    }

    Process {
        id: audioPorts
        command: ["pactl", "-f", "json", "list", "sinks"]
        stdout: StdioCollector {
            onStreamFinished: {
                const sinks = text.trim() ? JSON.parse(text) : [];
                status.audioPort = sinks.find(sink => sink.name === status.sinkName)?.active_port ?? "";
            }
        }
    }

    Process {
        id: audioPortEvents
        command: ["env", "LC_ALL=C", "pactl", "subscribe"]
        running: true
        onStarted: audioPortRefresh.start()
        onExited: audioPortRetry.start()
        stdout: SplitParser {
            onRead: line => {
                if (/^Event '[^']+' on (sink|server|card) #/.test(line))
                    audioPortRefresh.start();
            }
        }
    }

    Timer {
        id: audioPortRefresh
        interval: 50
        onTriggered: {
            if (!status.sinkName)
                return;
            if (audioPorts.running)
                restart();
            else
                audioPorts.running = true;
        }
    }

    Timer {
        id: audioPortRetry
        interval: 2000
        onTriggered: audioPortEvents.running = true
    }

    Process {
        id: keyboard
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim().startsWith("{"))
                    return;

                const devices = JSON.parse(text).keyboards;
                const current = devices.find(device => device.main) ?? devices[0];
                if (!current) {
                    status.keyboardLayout = "";
                    return;
                }

                const names = { English: "us", Russian: "ru", German: "de" };
                const keymap = current.active_keymap ?? "";
                status.keyboardLayout = current.layout?.split(",")[current.active_layout_index]
                                        ?? names[keymap.split(" ")[0]] ?? keymap;
            }
        }
    }

    Process {
        id: submapQuery
        command: ["hyprctl", "submap"]
        stdout: StdioCollector {
            onStreamFinished: {
                const name = text.trim();
                status.submap = name === "default" ? "" : name;
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout" || event.name === "configreloaded")
                keyboardRefresh.restart();
            if (event.name === "configreloaded" || (event.name === "custom" && event.data === "workspace-layout-changed"))
                Hyprland.refreshWorkspaces();
            if (event.name === "configreloaded") {
                submapQuery.running = true;
            } else if (event.name === "submap") {
                status.submap = event.data;
            }
        }
    }

    Timer {
        id: keyboardRefresh
        interval: 100
        onTriggered: keyboard.running = true
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            memory.reload();
            thermal.reload();
        }
    }

    Component.onCompleted: {
        brightnessRead.running = true;
        if (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")) {
            keyboardRefresh.start();
            submapQuery.running = true;
        }
    }
}
