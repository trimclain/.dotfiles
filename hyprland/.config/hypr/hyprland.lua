-------------------------------------------------------------------------------
--                                                                           --
--   ████████╗██████╗ ██╗███╗   ███╗ ██████╗██╗      █████╗ ██╗███╗   ██╗    --
--   ╚══██╔══╝██╔══██╗██║████╗ ████║██╔════╝██║     ██╔══██╗██║████╗  ██║    --
--      ██║   ██████╔╝██║██╔████╔██║██║     ██║     ███████║██║██╔██╗ ██║    --
--      ██║   ██╔══██╗██║██║╚██╔╝██║██║     ██║     ██╔══██║██║██║╚██╗██║    --
--      ██║   ██║  ██║██║██║ ╚═╝ ██║╚██████╗███████╗██║  ██║██║██║ ╚████║    --
--      ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝     ╚═╝ ╚═════╝╚══════╝╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝    --
--                                                                           --
--       Arthur McLain (trimclain)                                           --
--       mclain.it@gmail.com                                                 --
--       https://github.com/trimclain                                        --
--                                                                           --
-------------------------------------------------------------------------------

-- Lua Config for Hyprland v0.55+
-- Docs: https://wiki.hypr.land/configuring/

-- {{{ Preferences

---@opts: SUPER ("Windows" key) | ALT
local mainMod = "ALT"
local altMod = "SUPER"

-- use $TERMINAL from /etc/environment if available
local terminal = os.getenv("TERMINAL") or "kitty"
if terminal == "ghostty" then
    -- apparently this is faster: https://ghostty.org/docs/linux/systemd#hyprland
    terminal = "ghostty +new-window"
end

local browser = os.getenv("BROWSER") or "helium-browser"

-- local fileManager = "pcmanfm"
local screenlock = "hyprlock"

local cursorTheme = "Bibata-Modern-Classic"
local cursorSize = "20"
-- local cursorTheme = "volantes_cursors"
-- local cursorSize = "24"

-- Enable shadows and blur (disabling saves some battery)
local enableEffects = false

-- Workspace transitions; "jakoolit" also changes window, border, and fade animations.
---@type "fade" | "slide" | "bounce-slide" | "hyperzoom" | "cinematic" | "jakoolit"
local animationPreset = "fade"

-- }}}

-- {{{ Helpers

--- Quote a value for safe use in a POSIX shell command
---@param value any the value to quote (will be converted to a string)
---@return string value_str single-quoted, shell-safe representation of the value
local function shell_quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

--- Dispatch notification using notify-send
---@param msg string notification message
---@param title string? notification title
---@param level string? the urgency level (low, normal, critical)
---@param timeout number? timeout in milliseconds
---@return HL.Dispatcher exec_cmd_dsp hyprland dispatcher for exec_cmd
local function notify(msg, title, level, timeout)
    title = title or "Hyprland Notification"
    level = level or "normal"
    timeout = timeout or 5000
    return hl.dsp.exec_cmd(
        "notify-send " .. " -t " .. timeout .. " -u " .. level .. " " .. shell_quote(title) .. " " .. shell_quote(msg)
    )
end

-- }}}

-- {{{ Environment

-- See https://wiki.hypr.land/configuring/core/environment-variables/
hl.env("XCURSOR_SIZE", cursorSize)
hl.env("XCURSOR_THEME", cursorTheme)
hl.env("HYPRCURSOR_SIZE", cursorSize)
hl.env("HYPRCURSOR_THEME", cursorTheme)

-- }}}

-- {{{ Monitors

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local function applyMonitorLayout()
    hl.exec_cmd("~/.local/bin/monitor-layout --startup")
end

hl.on("config.reloaded", function()
    -- The initial config load can happen before monitors are initialized.
    if #hl.get_monitors() > 0 then
        applyMonitorLayout()
    end
end)

-- }}}

-- {{{ Input

hl.config({
    -- See https://wiki.hypr.land/configuring/core/config-options/#input
    input = {
        -- See https://wiki.hypr.land/configuring/core/binds/keyboard-layouts/
        kb_layout = "us,ru",
        kb_variant = "",
        kb_model = "",
        kb_options = "grp:win_space_toggle,compose:caps",
        kb_rules = "",

        repeat_rate = 25,
        repeat_delay = 400, -- 600

        -- 0 -> cursor movement will not change focus
        -- 1 -> cursor movement will always change focus to the window under the cursor (default)
        -- 2 -> cursor focus will be detached from keyboard focus; clicking on a window will move keyboard focus to that window
        -- 3 -> cursor focus will be completely separate from keyboard focus; clicking on a window will not change keyboard focus
        follow_mouse = 2,

        -- 0 -> disable hover-focus overrides so follow_mouse = 0 also applies across tiled/floating boundaries
        -- 1 -> focus follows the cursor between tiled and floating windows (default)
        -- 2 -> also focus follows the cursor between floating windows
        float_switch_override_focus = 0,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true, -- false
            tap_to_click = true,
        },
    },
})

-- See https://wiki.hypr.land/configuring/core/binds/gestures/
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

-- See https://wiki.hypr.land/configuring/core/config-options/#cursor
hl.config({
    cursor = {
        hide_on_key_press = true, -- false
        -- 0 -> use hw cursors if possible, 1 -> don’t use hw cursors, 2 -> auto (default)
        -- disabled in v0.55 since it made cursor laggy on nvidia
        no_hardware_cursors = 1,
    },
})

-- }}}

-- {{{ Behavior

-- {{{ General

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    -- See https://wiki.hypr.land/configuring/core/config-options/#general
    general = {
        -- Default layout for all workspaces; workspace rules below override it.
        -- layout = "scrolling", -- "dwindle" (default), "master", "scrolling"

        -- Enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true, -- false

        -- See https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,
    },
})

-- }}}

-- {{{ Layouts

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/
hl.config({
    dwindle = {
        -- 0 -> split follows mouse (default)
        -- 1 -> always split to the left (new = left or top)
        -- 2 -> always split to the right (new = right or bottom)
        force_split = 2,
        -- if enabled, the split (side/top) will not change regardless of what happens to the container
        preserve_split = true,
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/
hl.config({
    master = {
        new_status = "slave", -- master, slave, inherit
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

-- }}}

-- {{{ Miscellaneous

hl.config({
    -- See https://wiki.hypr.land/configuring/core/config-options/#misc
    misc = {
        disable_hyprland_logo = true, -- false
        disable_splash_rendering = true, -- false
        -- mouse_move_enables_dpms = true, -- false
        mouse_move_focuses_monitor = false, -- true
        -- saves some battery; reload manually with `hyprctl reload`
        disable_autoreload = true, -- false
        focus_on_activate = true, -- false
        -- number of missed pings before showing the ANR (app not responding) dialog
        anr_missed_pings = 3, -- 5
    },

    -- See https://wiki.hypr.land/configuring/core/config-options/#debug
    -- debug = {
    --     disable_logs = false,
    -- },
})

-- }}}

-- {{{ Ecosystem and Permissions

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Permission changes here require a Hyprland restart and are not applied on-the-fly for security reasons

hl.config({
    -- See https://wiki.hypr.land/configuring/core/config-options/#ecosystem
    ecosystem = {
        no_update_news = true, -- false
        no_donation_nag = true, -- false
        -- enforce_permissions = true, -- false
    },
})

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-- }}}

-- }}}

-- {{{ Appearance

-- {{{ Spacing and Borders

hl.config({
    -- See https://wiki.hypr.land/configuring/core/config-options/#general
    general = {
        gaps_in = 4, -- 5
        gaps_out = 8, -- 20

        border_size = 2,

        -- See https://wiki.hypr.land/configuring/core/config-options/#general-colors for info about colors
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
    },
})

-- }}}

-- {{{ Decoration

hl.config({
    -- See https://wiki.hypr.land/configuring/core/config-options/#decoration
    decoration = {
        rounding = 7, -- 10
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = enableEffects,
            range = 4,
            render_power = 3,
            color = "0xee1a1a1a",
        },

        blur = {
            -- See https://wiki.hypr.land/configuring/core/config-options/#blur
            enabled = enableEffects,
            size = 3,
            passes = 1,
            vibrancy = 0.1696,
        },
    },
})

-- }}}

-- {{{ Animations

hl.config({
    -- See https://wiki.hypr.land/configuring/core/config-options/#animations
    animations = {
        enabled = true,
    },
})

if animationPreset == "jakoolit" then
    -- {{{ JaKooLit

    hl.curve("wind", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
    hl.curve("winIn", { type = "bezier", points = { { 0.1, 1.1 }, { 0.1, 1.1 } } })
    hl.curve("winOut", { type = "bezier", points = { { 0.3, -0.3 }, { 0.0, 1.0 } } })
    hl.curve("liner", { type = "bezier", points = { { 1.0, 1.0 }, { 1.0, 1.0 } } })
    hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
    hl.curve("smoothOut", { type = "bezier", points = { { 0.5, 0.0 }, { 0.99, 0.99 } } })
    hl.curve("smoothIn", { type = "bezier", points = { { 0.5, -0.5 }, { 0.68, 1.5 } } })
    hl.animation({ leaf = "windows", enabled = true, speed = 6.0, bezier = "wind", style = "slide" })
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 5.0, bezier = "winIn", style = "slide" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 3.0, bezier = "smoothOut", style = "slide" })
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 5.0, bezier = "wind", style = "slide" })
    hl.animation({ leaf = "border", enabled = true, speed = 1.0, bezier = "liner" })
    hl.animation({ leaf = "borderangle", enabled = true, speed = 100.0, bezier = "liner", style = "loop" })
    hl.animation({ leaf = "fade", enabled = true, speed = 3.0, bezier = "smoothOut" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = 5.0, bezier = "overshot" })
    hl.animation({ leaf = "workspacesIn", enabled = true, speed = 5.0, bezier = "winIn", style = "slide" })
    hl.animation({ leaf = "workspacesOut", enabled = true, speed = 5.0, bezier = "winOut", style = "slide" })

    -- }}}
else
    -- {{{ Defaults

    -- Default curves, see https://wiki.hypr.land/configuring/core/animations/#curves
    hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
    hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
    hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
    hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
    hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

    -- Default springs, see https://wiki.hypr.land/configuring/core/animations/#spring
    hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

    -- Default animations, see https://wiki.hypr.land/configuring/core/animations/
    hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
    hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
    hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
    hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
    hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
    hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
    hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
    hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
    hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
    hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
    hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
    hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

    -- }}}

    -- {{{ Workspace Transitions

    if animationPreset == "slide" then
        hl.animation({ leaf = "workspaces", enabled = true, speed = 6.00, bezier = "default", style = "slide" })
    elseif animationPreset == "fade" then
        hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
        hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
        hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
    elseif animationPreset == "bounce-slide" then
        hl.curve("bounceSlide", { type = "bezier", points = { { 0.2, 0.8 }, { 0.2, 1.25 } } })
        hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "bounceSlide", style = "slide" })
        hl.animation({ leaf = "workspacesIn", enabled = true, speed = 3.5, bezier = "bounceSlide", style = "slide" })
        hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.5, bezier = "bounceSlide", style = "slide" })
    elseif animationPreset == "hyperzoom" then
        hl.curve("warpCurve", { type = "bezier", points = { { 0.1, 0.1 }, { 0.15, 1 } } })
        hl.animation({ leaf = "workspaces", enabled = true, speed = 7.0, bezier = "warpCurve", style = "slidefade" })
        hl.animation({ leaf = "workspacesIn", enabled = true, speed = 7.0, bezier = "warpCurve", style = "slidefade" })
        hl.animation({ leaf = "workspacesOut", enabled = true, speed = 7.0, bezier = "warpCurve", style = "slidefade" })
    elseif animationPreset == "cinematic" then
        hl.curve("cineEase", { type = "bezier", points = { { 0.2, 0.9 }, { 0.15, 1 } } })
        hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "cineEase", style = "slidefadevert" })
        hl.animation({
            leaf = "workspacesIn",
            enabled = true,
            speed = 3.5,
            bezier = "cineEase",
            style = "slidefadevert",
        })
        hl.animation({
            leaf = "workspacesOut",
            enabled = true,
            speed = 3.5,
            bezier = "cineEase",
            style = "slidefadevert",
        })
    else
        error("Unknown animation preset: " .. tostring(animationPreset))
    end

    -- }}}
end

-- }}}

-- }}}

-- {{{ Rules

-- {{{ Windows

-- See https://wiki.hypr.land/configuring/core/rules/window-rules/

-- To get more information about a window class use `hyprctl clients`
hl.window_rule({
    name = "make-yad-float",
    match = { class = "^(yad)$" },
    float = true,
})

hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "float-telegram-media-viewer",
    match = { initial_class = "^org\\.telegram\\.desktop$", initial_title = "^Media viewer$" },
    float = true,
})

hl.window_rule({
    name = "float-chromium-extension-popouts",
    -- Chromium app IDs are shared with installed web apps; also require the generated initial title.
    match = {
        xwayland = false,
        initial_class = "^chrome-[a-p]{32}-.+$",
        initial_title = "^_crx_[a-p]{32}$",
    },
    float = true,
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

-- }}}

-- {{{ Workspaces

-- See https://wiki.hypr.land/configuring/core/rules/workspace-rules/

hl.workspace_rule({ workspace = "3", layout = "scrolling" })
hl.workspace_rule({ workspace = "4", layout = "dwindle" })
hl.workspace_rule({ workspace = "5", layout = "scrolling" })
hl.workspace_rule({ workspace = "6", layout = "scrolling" })

-- }}}

-- }}}

-- {{{ Keybindings

-- Descriptions use "Group: Action" for the Quickshell keybinding help overlay.
hl.bind(mainMod .. " + SHIFT + slash", hl.dsp.exec_cmd("qs ipc call keybinds toggle"), {
    description = "Session: Show keybinding help",
    submap_universal = true,
})
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd("qs ipc call keybinds toggle"), {
    description = "Session: Show keybinding help",
    submap_universal = true,
})

-- See https://wiki.hypr.land/configuring/core/binds/

-- {{{ Applications

hl.bind(
    mainMod .. " + RETURN",
    hl.dsp.exec_cmd(terminal),
    { submap_universal = true, description = "Applications: Open terminal" }
) -- just in case, make it work in submaps
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser), { description = "Applications: Open browser" })

-- Application launcher
hl.bind(
    mainMod .. " + D",
    hl.dsp.exec_cmd("qs ipc call launcher toggleApps"),
    { description = "Applications: Open application launcher" }
)

hl.bind(
    altMod .. " + CTRL + W",
    hl.dsp.exec_cmd("qs ipc call wallpaper toggle"),
    { description = "Applications: Choose wallpaper" }
)

-- Power menu
hl.bind(
    mainMod .. " + 0",
    hl.dsp.exec_cmd("qs ipc call launcher togglePower"),
    { description = "Applications: Open power menu" }
)

-- }}}

-- {{{ Session Controls

hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"), { description = "Session: Reload configuration" })
hl.bind(
    mainMod .. " + SHIFT + E",
    -- TODO: try hyprshutdown?
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"),
    { description = "Session: Exit Hyprland" }
)

-- Screen locker
hl.bind(altMod .. " + L", hl.dsp.exec_cmd(screenlock), { description = "Session: Lock screen" })

-- }}}

-- {{{ Windows

hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Windows: Close window" })
hl.bind(mainMod .. " + W", hl.dsp.window.close(), { description = "Windows: Close window" })

-- Move focus
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }), { description = "Windows: Focus left" })
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }), { description = "Windows: Focus right" })
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }), { description = "Windows: Focus up" })
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }), { description = "Windows: Focus down" })

hl.bind(mainMod .. " + N", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, { description = "Windows: Focus and raise next window" })

hl.bind(
    mainMod .. "+ SHIFT + H",
    hl.dsp.window.move({ direction = "left" }),
    { description = "Windows: Move window left" }
)
hl.bind(
    mainMod .. "+ SHIFT + L",
    hl.dsp.window.move({ direction = "right" }),
    { description = "Windows: Move window right" }
)
hl.bind(mainMod .. "+ SHIFT + K", hl.dsp.window.move({ direction = "up" }), { description = "Windows: Move window up" })
hl.bind(
    mainMod .. "+ SHIFT + J",
    hl.dsp.window.move({ direction = "down" }),
    { description = "Windows: Move window down" }
)

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.config({
    -- https://wiki.hypr.land/configuring/core/config-options/#binds
    binds = {
        drag_threshold = 10, -- Fire a drag event only after dragging for more than 10px
    },
})

-- INFO: LMB -> 272; RMB -> 273; MMB -> 274
-- use `wev` to detect other mouse button key codes
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Windows: Drag window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows: Resize window" })

hl.bind(
    mainMod .. " + F",
    hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }),
    { description = "Windows: Fullscreen" }
)
hl.bind(mainMod .. " + SPACE", hl.dsp.window.float({ action = "toggle" }), { description = "Windows: Toggle floating" })

-- }}}

-- {{{ Layouts and Resizing

local workspaceLayouts = { "dwindle", "master", "scrolling" }

local function cycleWorkspaceLayout(direction)
    local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
    if not workspace then
        return
    end

    local nextLayout = workspaceLayouts[1]
    for index, layout in ipairs(workspaceLayouts) do
        if layout == workspace.tiled_layout then
            nextLayout = workspaceLayouts[(index - 1 + direction) % #workspaceLayouts + 1]
            break
        end
    end

    hl.workspace_rule({ workspace = workspace.addressable_name, layout = nextLayout })
    -- Apply the rule before IPC clients fetch the workspace again.
    hl.exec_scheduled_prop_refresh_immediately()
    hl.dispatch(hl.dsp.event("workspace-layout-changed"))
end

hl.bind(mainMod .. " + TAB", function()
    cycleWorkspaceLayout(1)
end, { description = "Layouts: Next workspace layout" })

hl.bind(mainMod .. " + SHIFT + TAB", function()
    cycleWorkspaceLayout(-1)
end, { description = "Layouts: Previous workspace layout" })

-- Scrolling Layout
local function scrollingAction(message, fallback)
    return function()
        local window = hl.get_active_window()
        if window and not window.floating and window.workspace and window.workspace.tiled_layout == "scrolling" then
            hl.dispatch(hl.dsp.layout(message))
        elseif fallback then
            hl.dispatch(fallback)
        end
    end
end

local function scrollingEdgeAction(message, wrapOption)
    return function()
        local window = hl.get_active_window()
        if not window or window.floating or not window.workspace or window.workspace.tiled_layout ~= "scrolling" then
            return
        end

        -- Stop at the edge, then restore the user's wrapping preference even if a dispatch fails.
        local wrap = hl.get_config("scrolling." .. wrapOption)
        hl.config({ scrolling = { [wrapOption] = false } })
        local ok, err = pcall(function()
            -- The window count bounds the number of columns, including stacked windows.
            for _ = 1, window.workspace.windows do
                hl.dispatch(hl.dsp.layout(message))
            end
        end)
        hl.config({ scrolling = { [wrapOption] = wrap } })
        if not ok then
            error(err)
        end
    end
end

hl.bind(mainMod .. " + C", scrollingAction("center"), { description = "Layouts: Center scrolling column" })
hl.bind(
    mainMod .. " + Home",
    scrollingEdgeAction("focus l", "wrap_focus"),
    { description = "Layouts: Focus first scrolling column" }
)
hl.bind(
    mainMod .. " + End",
    scrollingEdgeAction("focus r", "wrap_focus"),
    { description = "Layouts: Focus last scrolling column" }
)
hl.bind(
    mainMod .. " + CTRL + Home",
    scrollingEdgeAction("swapcol l", "wrap_swapcol"),
    { description = "Layouts: Move scrolling column to first position" }
)
hl.bind(
    mainMod .. " + CTRL + End",
    scrollingEdgeAction("swapcol r", "wrap_swapcol"),
    { description = "Layouts: Move scrolling column to last position" }
)
hl.bind(
    mainMod .. " + bracketleft",
    scrollingAction("consume_or_expel prev"),
    { description = "Layouts: Combine or split window into left column" }
)
hl.bind(
    mainMod .. " + bracketright",
    scrollingAction("consume_or_expel next"),
    { description = "Layouts: Combine or split window into right column" }
)
hl.bind(
    mainMod .. " + CTRL + R",
    scrollingAction("colresize +conf"),
    { description = "Layouts: Next scrolling column width" }
)
hl.bind(
    mainMod .. " + CTRL + SHIFT + R",
    scrollingAction("colresize -conf"),
    { description = "Layouts: Previous scrolling column width" }
)

-- Resize windows
hl.bind(
    mainMod .. " + MINUS",
    scrollingAction("colresize -0.1", hl.dsp.window.resize({ x = -40, y = 0, relative = true })),
    { description = "Layouts: Decrease column or window width" }
)
hl.bind(
    mainMod .. " + EQUAL",
    scrollingAction("colresize +0.1", hl.dsp.window.resize({ x = 40, y = 0, relative = true })),
    { description = "Layouts: Increase column or window width" }
)
hl.bind(
    mainMod .. "+ left",
    hl.dsp.window.resize({ x = -40, y = 0, relative = true }),
    { description = "Layouts: Decrease window width" }
)
hl.bind(
    mainMod .. "+ right",
    hl.dsp.window.resize({ x = 40, y = 0, relative = true }),
    { description = "Layouts: Increase window width" }
)
hl.bind(
    mainMod .. " + CTRL + H",
    scrollingAction("swapcol l", hl.dsp.window.resize({ x = -40, y = 0, relative = true })),
    { description = "Layouts: Move scrolling column left or decrease window width" }
)
hl.bind(
    mainMod .. " + CTRL + L",
    scrollingAction("swapcol r", hl.dsp.window.resize({ x = 40, y = 0, relative = true })),
    { description = "Layouts: Move scrolling column right or increase window width" }
)

-- }}}

-- {{{ Workspaces and Monitors

for i = 1, 9 do
    -- Switch workspaces with mainMod + [1-9]
    hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }), { description = "Workspaces: Switch workspace" })
    -- Move active window to a workspace with mainMod + SHIFT + [1-9]
    hl.bind(
        mainMod .. " + SHIFT + " .. i,
        hl.dsp.window.move({ workspace = i, follow = false }),
        { description = "Workspaces: Move window to workspace" }
    )
end

-- Switch between monitors
-- See https://wiki.hypr.land/configuring/core/dispatchers/#general
hl.bind(mainMod .. " + period", hl.dsp.focus({ monitor = "+1" }), { description = "Workspaces: Focus next monitor" })
hl.bind(mainMod .. " + comma", hl.dsp.focus({ monitor = "-1" }), { description = "Workspaces: Focus previous monitor" })

-- Choose a display layout with the Quickshell monitor-layout chooser
hl.bind(
    altMod .. " + M",
    hl.dsp.exec_cmd("qs ipc call monitors toggle"),
    { description = "Workspaces: Choose display layout" }
)

-- }}}

-- {{{ Submaps

-- See https://wiki.hypr.land/configuring/core/binds/submaps/
-- Resize
hl.bind(altMod .. " + R", hl.dsp.submap("resize"), { description = "Submaps: Enter resize mode" })
hl.define_submap("resize", function()
    hl.bind(
        "right",
        hl.dsp.window.resize({ x = 10, y = 0, relative = true }),
        { repeating = true, description = "Submaps: Increase width" }
    )
    hl.bind(
        "left",
        hl.dsp.window.resize({ x = -10, y = 0, relative = true }),
        { repeating = true, description = "Submaps: Decrease width" }
    )
    hl.bind(
        "up",
        hl.dsp.window.resize({ x = 0, y = 10, relative = true }),
        { repeating = true, description = "Submaps: Increase height" }
    )
    hl.bind(
        "down",
        hl.dsp.window.resize({ x = 0, y = -10, relative = true }),
        { repeating = true, description = "Submaps: Decrease height" }
    )

    hl.bind(
        "L",
        hl.dsp.window.resize({ x = 10, y = 0, relative = true }),
        { repeating = true, description = "Submaps: Increase width" }
    )
    hl.bind(
        "H",
        hl.dsp.window.resize({ x = -10, y = 0, relative = true }),
        { repeating = true, description = "Submaps: Decrease width" }
    )
    hl.bind(
        "K",
        hl.dsp.window.resize({ x = 0, y = 10, relative = true }),
        { repeating = true, description = "Submaps: Increase height" }
    )
    hl.bind(
        "J",
        hl.dsp.window.resize({ x = 0, y = -10, relative = true }),
        { repeating = true, description = "Submaps: Decrease height" }
    )

    hl.bind("escape", hl.dsp.submap("reset"), { description = "Submaps: Exit submap" })
end)

-- }}}

-- {{{ Switches

-- View available switches with `hyprctl devices`.
-- Systemd HandleLidSwitch settings in logind.conf may conflict with
-- Hyprland's laptop lid switch configuration.
-- See https://wiki.hypr.land/configuring/core/binds/switches/

-- Trigger when the switch is toggled.
-- hl.bind("switch:[switch name]", hl.dsp.exec_cmd("swaylock"), { locked = true })
-- Trigger when the switch is turning on.
-- hl.bind("switch:on:[switch name]", hl.dsp.exec_cmd("notify-send 'yooo'"), { locked = true })
-- Trigger when the switch is turning off.
-- hl.bind("switch:off:[switch name]", hl.dsp.exec_cmd("notify-send 'among us'"), { locked = true })

-- }}}

-- {{{ Screenshots and Reminders

hl.bind(
    mainMod .. " + P",
    hl.dsp.exec_cmd("~/.local/bin/screenshot screen"),
    { description = "Screenshots: Screenshot screen" }
)
hl.bind(
    mainMod .. " + S",
    hl.dsp.exec_cmd("~/.local/bin/screenshot region"),
    { description = "Screenshots: Screenshot region" }
)
-- Bad habbit from windows
hl.bind(
    "SUPER + SHIFT + S",
    hl.dsp.exec_cmd("~/.local/bin/screenshot region"),
    { description = "Screenshots: Screenshot region" }
)

-- Compose-key reminder (available while locked)
hl.bind(
    altMod .. " + D",
    notify("Use the Compose Key &lt;CAPS&gt;", "Hyprland Friendly Reminder"),
    { locked = true, description = "Screenshots: Compose key reminder" }
)

-- }}}

-- {{{ Audio and Brightness

-- Adjust brightness through the shared helper script
hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("~/.local/bin/brightness-control --increase"),
    { locked = true, repeating = true, description = "Media: Increase brightness" }
)
hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("~/.local/bin/brightness-control --decrease"),
    { locked = true, repeating = true, description = "Media: Decrease brightness" }
)

-- Control output volume and microphone through the shared helper script
hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("~/.local/bin/volume-control --increase"),
    { locked = true, repeating = true, description = "Media: Increase volume" }
)
hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("~/.local/bin/volume-control --decrease"),
    { locked = true, repeating = true, description = "Media: Decrease volume" }
)
hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("~/.local/bin/volume-control --toggle-mute"),
    { locked = true, description = "Media: Toggle audio mute" }
)
hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("~/.local/bin/volume-control --toggle-micro-mute"),
    { locked = true, description = "Media: Toggle microphone mute" }
)
hl.bind(
    altMod .. " + P",
    hl.dsp.exec_cmd("~/.local/bin/volume-control --toggle-micro-mute"),
    { locked = true, description = "Media: Toggle microphone mute" }
)

-- }}}

-- {{{ Application Integrations

-- See https://wiki.hypr.land/configuring/core/binds/globals/
-- pass the default OBS "Start/Stop Recording" keybind to make it work globally
--hl.bind("SUPER + F10", hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" }))
-- Send SUPER + F4 to OBS when SUPER + F10 is pressed
--hl.bind("SUPER + F10", hl.dsp.send_shortcut({ mods = "SUPER", key = "F4", window = "class:^(TeamSpeak 3)$" }))

--- Discord
-- Match both the native Wayland Flatpak app ID and the XWayland class.
-- Send Discord's built-in shortcuts to bypass its Wayland mouse keybind recorder.
hl.bind(
    mainMod .. " + mouse:276",
    hl.dsp.send_shortcut({ mods = "CTRL SHIFT", key = "M", window = "class:^(discord|com\\.discordapp\\.Discord)$" }),
    { description = "Applications: Toggle Discord mute" }
) -- Toggle Mute
hl.bind(
    mainMod .. " + mouse:275",
    hl.dsp.send_shortcut({ mods = "CTRL SHIFT", key = "D", window = "class:^(discord|com\\.discordapp\\.Discord)$" }),
    { description = "Applications: Toggle Discord deafen" }
) -- Toggle Deafen

--- Handy
-- Use Handy's CLI on Wayland: press once to record, again to transcribe.
hl.bind(
    "CTRL + SHIFT + G",
    hl.dsp.exec_cmd("handy --toggle-transcription"),
    { description = "Applications: Toggle Handy transcription" }
)

-- }}}

-- }}}

-- {{{ Autostart

-- See https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function()
    -- Apply the monitor layout before starting session applications.
    applyMonitorLayout()

    -- Cursor theme
    hl.exec_cmd("hyprctl setcursor " .. cursorTheme .. " " .. cursorSize)

    -- Status bar, launcher, notifications, and wallpaper
    hl.exec_cmd("qs --no-duplicate")

    -- Network Manager
    hl.exec_cmd("nm-applet --indicator")

    -- Tailscale Tray Icon
    hl.exec_cmd("tailscale systray")

    -- Authentication Agent for GUI sudo popups
    hl.exec_cmd("systemctl --user start hyprpolkitagent")

    -- Idle Manager
    hl.exec_cmd("hypridle")

    -- Blue Light Manager
    -- hl.exec_cmd("hyprsunset")

    -- Speech-to-text
    -- hl.exec_cmd("handy --start-hidden")
end)

-- }}}

-- vim:foldmethod=marker
