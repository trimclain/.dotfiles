pragma ComponentBehavior: Bound

/*
System Requirements:
  Optional:
    - kitty, or the terminal configured in Theme.menu.terminalCommand — needed
      for terminal applications; GUI applications and power actions work without it.
    - hyprshutdown — closes apps before reboot or shutdown. The menu falls back to systemctl when absent.
*/
import QtQuick
import qs
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Quickshell selects a concrete window backend at runtime.
PanelWindow { // qmllint disable uncreatable-type
    id: menu

    property bool power: false
    property bool searchablePower: false
    readonly property bool powerTiles: power && !searchablePower
    readonly property bool showSearch: !powerTiles
    property var usageCounts: ({})

    function usageCount(id: string): real {
        const count = usageCounts[id];
        return Number.isSafeInteger(count) && count > 0 ? count : 0;
    }

    function recordLaunch(id: string): void {
        const counts = Object.assign({}, usageCounts);
        counts[id] = Math.min(usageCount(id) + 1, Number.MAX_SAFE_INTEGER);
        usageCounts = counts;
        usageFile.setText(JSON.stringify(usageCounts, null, 2) + "\n");
    }

    FileView {
        id: usageFile
        path: Quickshell.statePath("launcher-usage.json")
        blockLoading: true
        blockWrites: true
        atomicWrites: true
        watchChanges: true
        printErrors: false // A missing file is normal before the first launch.
        onFileChanged: reload()
        onTextChanged: loadCounts()
        Component.onCompleted: loadCounts()

        function loadCounts(): void {
            const text = this.text().trim();
            if (!text) {
                menu.usageCounts = ({});
                return;
            }
            try {
                const counts = JSON.parse(text);
                if (!counts || typeof counts !== "object" || Array.isArray(counts))
                    throw new Error("Expected an object of application IDs and counts");
                const validCounts = Object.create(null);
                for (const id of Object.keys(counts)) {
                    const count = counts[id];
                    if (Number.isSafeInteger(count) && count > 0)
                        validCounts[id] = count;
                }
                menu.usageCounts = validCounts;
            } catch (error) {
                console.warn("Could not load launcher usage counts:", error);
            }
        }
        onSaveFailed: error => console.warn("Could not save launcher usage counts:", error)
    }

    readonly property var powerEntries: [
        { name: "󰒲 AFK", label: "AFK", title: "Suspend", icon: "󰒲", accent: Theme.menu.suspendColor, command: ["systemctl", "suspend"] },
        { name: " Reboot", label: "Reboot", title: "Reboot", icon: "", accent: Theme.menu.rebootColor, command: shutdownCommand("reboot", "Rebooting...") },
        { name: " Shutdown", label: "Shutdown", title: "Shutdown", icon: "", accent: Theme.menu.shutdownColor, command: shutdownCommand("poweroff", "Shutting down...") }
    ]

    function shutdownCommand(action: string, label: string): var {
        return [
            "sh", "-c",
            'if command -v hyprshutdown >/dev/null 2>&1; then exec hyprshutdown --top-label "$1" --post-cmd "$2"; fi; exec systemctl "$3" --no-wall',
            "quickshell-power", label, "systemctl " + action + " --no-wall", action
        ];
    }

    function escapeHtml(text: string): string {
        return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    function highlightMatches(text: string, query: string): string {
        const terms = query.toLowerCase().trim().split(/\s+/).filter(Boolean);
        const folded = text.toLowerCase();
        const ranges = [];
        for (const term of terms) {
            let start = folded.indexOf(term);
            while (start !== -1) {
                ranges.push({ start: start, end: start + term.length });
                start = folded.indexOf(term, start + 1);
            }
        }
        ranges.sort((a, b) => a.start - b.start);
        const merged = [];
        for (const range of ranges) {
            const last = merged[merged.length - 1];
            if (last && range.start <= last.end)
                last.end = Math.max(last.end, range.end);
            else
                merged.push(range);
        }
        let result = "";
        let offset = 0;
        for (const range of merged) {
            result += escapeHtml(text.slice(offset, range.start));
            result += '<b><u><font color="' + Theme.menu.matchForeground + '">'
                + escapeHtml(text.slice(range.start, range.end)) + '</font></u></b>';
            offset = range.end;
        }
        return result + escapeHtml(text.slice(offset));
    }

    // Lower ranks are more relevant. Usage only breaks ties within a rank.
    function matchRank(entry: var, query: string, terms: var): int {
        if (!query)
            return 0;
        const name = entry.name.toLowerCase();
        if (name === query)
            return 0;
        if (name.startsWith(query))
            return 1;
        const words = name.split(/[\s._()/\-]+/);
        if (terms.every(term => words.some(word => word.startsWith(term))))
            return 2;
        if (terms.every(term => name.includes(term)))
            return 3;
        const metadata = [name, entry.genericName, ...entry.keywords].join(" ").toLowerCase();
        if (terms.every(term => metadata.includes(term)))
            return 4;
        const description = metadata + " " + entry.comment.toLowerCase();
        return terms.every(term => description.includes(term)) ? 5 : -1;
    }

    readonly property var entries: {
        const query = search.text.toLowerCase().trim().replace(/\s+/g, " ");
        const terms = query.split(" ").filter(Boolean);
        if (power) {
            return powerEntries.filter(entry => !searchablePower || entry.label.toLowerCase().startsWith(query));
        }
        return DesktopEntries.applications.values.map(entry => ({
            entry: entry,
            rank: menu.matchRank(entry, query, terms)
        })).filter(match => match.rank >= 0).sort((a, b) => {
            return a.rank - b.rank
                || menu.usageCount(b.entry.id) - menu.usageCount(a.entry.id)
                || a.entry.name.localeCompare(b.entry.name);
        }).map(match => match.entry);
    }

    function toggle(isPower: bool, target: ShellScreen, searchable: bool): void {
        if (visible && power === isPower && searchablePower === searchable && screen === target) {
            visible = false;
            return;
        }
        power = isPower;
        searchablePower = searchable;
        screen = target;
        search.text = "";
        results.currentIndex = entries.length ? 0 : -1;
        visible = true;
        search.forceActiveFocus();
    }

    function moveSelection(delta: int): void {
        if (entries.length)
            results.currentIndex = (results.currentIndex + delta + entries.length) % entries.length;
    }

    function activate(index: int): void {
        const entry = entries[index];
        if (!entry)
            return;
        visible = false;
        if (power) {
            Quickshell.execDetached(entry.command);
        } else if (entry.runInTerminal) {
            Quickshell.execDetached({
                command: [...Theme.menu.terminalCommand, ...entry.command],
                workingDirectory: entry.workingDirectory
            });
        } else {
            entry.execute();
        }
        if (!power)
            recordLaunch(entry.id);
    }

    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-menu"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onEntriesChanged: results.currentIndex = entries.length ? 0 : -1
    onVisibleChanged: {
        if (visible)
            search.forceActiveFocus();
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.menu.backdrop
        MouseArea {
            anchors.fill: parent
            onClicked: menu.visible = false
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(menu.powerTiles ? Theme.menu.powerWidth : Theme.menu.width, parent.width - 24)
        height: Math.min(content.implicitHeight + 2 * Theme.menu.padding, parent.height - 24)
        radius: Theme.menu.cornerRadius
        color: Theme.menu.background
        border.color: Theme.menu.border
        border.width: 1

        // Prevent clicks in the card's padding from dismissing the menu.
        MouseArea { anchors.fill: parent }

        Column {
            id: content
            anchors.fill: parent
            anchors.margins: Theme.menu.padding
            spacing: 12

            PowerActions {
                visible: menu.powerTiles
                width: parent.width
                entries: menu.powerEntries
                currentIndex: results.currentIndex
                onSelectionRequested: index => results.currentIndex = index
                onActivated: index => menu.activate(index)
                onDismissed: menu.visible = false
            }

            Item {
                width: parent.width
                height: menu.showSearch ? Theme.menu.searchHeight : 0
                opacity: menu.showSearch ? 1 : 0

                Rectangle {
                    id: searchIcon
                    width: Theme.menu.searchHeight
                    height: parent.height
                    radius: Theme.menu.searchCornerRadius
                    color: Theme.menu.searchForeground

                    Text {
                        anchors.centerIn: parent
                        text: menu.power ? "" : ""
                        color: Theme.menu.searchIconForeground
                        font.family: Theme.menu.searchFontFamily
                        font.pixelSize: Theme.menu.fontPixelSize
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: search.forceActiveFocus()
                    }
                }

                TextInput {
                    id: search
                    anchors.left: searchIcon.right
                    anchors.leftMargin: Theme.menu.searchSpacing
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    clip: true
                    focus: true
                    color: Theme.menu.searchForeground
                    selectionColor: Theme.menu.selected
                    font.family: Theme.menu.searchFontFamily
                    font.pixelSize: Theme.menu.fontPixelSize
                    verticalAlignment: TextInput.AlignVCenter
                    selectByMouse: true
                    activeFocusOnTab: true
                    readOnly: menu.powerTiles

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !search.text && menu.showSearch
                        text: "Search..."
                        color: Theme.menu.searchForeground
                        font: search.font
                    }

                    Keys.onLeftPressed: event => {
                        if (menu.powerTiles)
                            menu.moveSelection(-1);
                        else
                            event.accepted = false;
                    }
                    Keys.onRightPressed: event => {
                        if (menu.powerTiles)
                            menu.moveSelection(1);
                        else
                            event.accepted = false;
                    }
                    Keys.onEscapePressed: menu.visible = false
                    Keys.onDownPressed: menu.moveSelection(1)
                    Keys.onUpPressed: menu.moveSelection(-1)
                    Keys.onTabPressed: event => menu.moveSelection(event.modifiers & Qt.ShiftModifier ? -1 : 1)
                    Keys.onBacktabPressed: menu.moveSelection(-1)
                    Keys.onReturnPressed: menu.activate(results.currentIndex)
                    Keys.onEnterPressed: menu.activate(results.currentIndex)
                }
            }

            ListView {
                id: results
                visible: !menu.powerTiles
                width: parent.width
                height: Math.max(0, Math.min(
                    (menu.power ? menu.powerEntries.length : Theme.menu.visibleRows) * Theme.menu.rowHeight,
                    menu.height - 48 - 2 * Theme.menu.padding
                        - Theme.menu.searchHeight))
                clip: true
                model: menu.entries
                boundsBehavior: Flickable.StopAtBounds
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                implicitHeight: height

                delegate: Rectangle {
                    id: resultRow
                    required property var modelData
                    required property int index
                    width: results.width
                    height: Theme.menu.rowHeight
                    radius: 5
                    color: results.currentIndex === index ? Theme.menu.selected : "transparent"
                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        text: menu.power
                            ? menu.escapeHtml(resultRow.modelData.icon + " ") + menu.highlightMatches(resultRow.modelData.label, search.text)
                            : menu.highlightMatches(resultRow.modelData.name, search.text)
                        textFormat: Text.StyledText
                        color: Theme.menu.foreground
                        font.family: Theme.menu.fontFamily
                        font.pixelSize: Theme.menu.fontPixelSize
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: results.currentIndex = resultRow.index
                        onClicked: menu.activate(resultRow.index)
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: results.count === 0
                    text: menu.power ? "No matching actions" : "No applications found"
                    color: Theme.menu.muted
                    font.family: Theme.menu.fontFamily
                    font.pixelSize: Theme.menu.fontPixelSize
                }
            }
        }
    }
}
