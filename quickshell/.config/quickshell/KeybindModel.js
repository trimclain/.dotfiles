/*
System Requirements:
  - JavaScript runtime provided by Qt QML (qt6-declarative)
  - Hyprland keybinding data from hyprctl
*/

// Build a display model from Hyprland's live IPC response, never from config text.
function shortcut(bind) {
    const names = [[64, "Super"], [8, "Alt"], [4, "Ctrl"], [1, "Shift"],
                   [2, "Caps"], [16, "Mod2"], [32, "Mod3"], [128, "Mod5"]];
    const modifiers = names.filter(pair => bind.modmask & pair[0]).map(pair => pair[1]);
    const aliases = { RETURN: "Enter", SPACE: "Space", slash: "/", period: ".",
        comma: ",", bracketleft: "[", bracketright: "]", MINUS: "−", EQUAL: "=",
        "mouse:272": "LMB drag", "mouse:273": "RMB drag", "mouse:275": "Mouse 4",
        "mouse:276": "Mouse 5" };
    const key = bind.key || (bind.keycode ? "code:" + bind.keycode : "Any key");
    return [...modifiers, aliases[key] || key].join(" + ") + (bind.release ? " (release)" : "");
}

// Treat shortcut separators consistently: Alt+H, Alt + H and Alt H match alike.
function searchText(text) {
    return text.toLowerCase().replace(/−/g, "-").replace(/\+/g, " ")
        .replace(/\bcontrol\b/g, "ctrl").replace(/\breturn\b/g, "enter")
        .replace(/\bescape\b/g, "esc");
}

function groups(binds, query) {
    const result = [];
    const terms = searchText(query).trim().split(/\s+/).filter(Boolean);
    const keyQuery = query.includes("+") || query.trim().length === 1;
    for (const bind of binds) {
        const description = (bind.description || "").trim();
        const colon = description.indexOf(": ");
        const category = colon > 0 ? description.slice(0, colon) : "Other";
        const label = colon > 0 ? description.slice(colon + 2) : description || "Undescribed binding";
        const group = bind.submap ? "Submap: " + bind.submap : category;
        const keys = shortcut(bind);
        // Keep Hyprland's original key name searchable alongside the displayed symbol.
        const shiftedSlash = (bind.modmask & 1) && /^(slash|\/)$/.test(bind.key) ? " ? question" : "";
        const searchable = searchText(group + " " + label + " " + keys + " "
            + (bind.key || "") + shiftedSlash);
        const keyTerms = searchText(keys + " " + (bind.key || "") + shiftedSlash)
            .split(/\s+/).filter(Boolean);
        if (!terms.every(term => keyQuery ? keyTerms.includes(term) : searchable.includes(term)))
            continue;
        let section = result.find(section => section.title === group);
        if (!section) {
            section = { title: group, rows: [] };
            result.push(section);
        }
        // Alternate keys for the same action share a row, scoped to their submap.
        let row = section.rows.find(row => row.label === label);
        if (!row) {
            row = { label: label, shortcuts: [] };
            section.rows.push(row);
        }
        if (!row.shortcuts.includes(keys))
            row.shortcuts.push(keys);
    }
    for (const section of result) {
        for (const row of section.rows) {
            // Compact the generated workspace bindings without hiding partial searches.
            if (row.shortcuts.length === 9) {
                const prefix = row.shortcuts[0].replace(/[1-9]$/, "");
                if (row.shortcuts.every((key, index) => key === prefix + (index + 1)))
                    row.shortcuts = [prefix + "1…9"];
            }
        }
    }
    return result;
}
