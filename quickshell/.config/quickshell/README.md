# Quickshell

Status bar, app launcher, power menu, wallpaper picker, notifications, and keybinding help for Hyprland.

## Setup

Install this directory as `~/.config/quickshell`. Hyprland starts it with
`qs --no-duplicate`; use the same command to start it manually.

Requires Quickshell with Qt Quick Controls, Layouts, and Wayland support,
Hyprland, and a session D-Bus connection. Arch's `quickshell` package includes
the Qt dependencies.

| Feature | Dependencies |
| --- | --- |
| Audio | PipeWire and WirePlumber; optional `pactl` and `pavucontrol` |
| Brightness | `brightnessctl`, `udevadm`, and backlight permissions |
| Network | Bash, `ip`, `awk`; NetworkManager and `nm-connection-editor` for Wi-Fi controls |
| Battery | UPower |
| Power actions | systemd |
| Wallpapers | Bash, coreutils, findutils; optional `qt6-imageformats` for WebP |
| Display layout | `hyprctl` and this repo's `monitor-layout` script (`bin`) |
| Keybinding help | `hyprctl` |
| Script notifications | `notify-send` |

Stop dunst with `pkill -x dunst` if it is already handling notifications.

## Controls

| Action | Control |
| --- | --- |
| App launcher | Alt+D, or right-click the bar's power button |
| Keybinding help | Alt+/ or Alt+? |
| Wallpaper picker | Super+Ctrl+W |
| Display layout | Super+M, then 1 / 2 / E / D or arrows and Enter |
| Random wallpaper | `qs ipc call wallpaper random` |
| Searchable power menu | Alt+0 |
| Power buttons | Left-click the bar's power button |
| Select / open / close | Arrows / Enter / Escape |
| Month / year calendar | Left / right-click the clock |
| Browse calendar | Left/Right; Up/Down for years |
| Calendar view / today / copy date | Y / T / C |
| Notification action / dismiss | Left or middle-click |
| Clear notifications | Right-click a notification |

## Keybinding help

Search by action, group, or key. `L` matches the L key; `Alt+L` also requires
Alt. Escape closes the overlay.

Bindings come from Hyprland. Use `Group: Action` descriptions to group them;
submaps get separate sections.

## Wallpapers

Put static JPEG, PNG, or WebP images in `~/personal/media/wallpapers`
(falls back to `~/wallpapers`). Subfolders are ignored. Type in the picker
to filter by filename. The selected image fills every screen and is restored
on startup. Hyprlock uses the same image through
`~/.local/state/quickshell/current-wallpaper`.

## Customize

Edit [Theme.qml](Theme.qml) for fonts, colors, layout, and notification settings.
Changes reload automatically. Set `menu.terminalCommand` for your terminal.

Preferred fonts: **Maple Mono NF** for the bar/calendar, **GeistMono Nerd Font
Mono** for menus, and **BlexMono Nerd Font Mono** for notifications. Installed
fallbacks are selected automatically; icons work best with a Nerd Font.
Font installation is separate from `make hyprland`.

## Development

Hyprland bindings call this config's IPC handlers. When renaming an IPC
target or method, update the corresponding calls in the Hyprland config.

Local QML types use `import qs`. If qmllint cannot resolve these imports,
configure its import paths and module metadata rather than changing
working runtime imports.
