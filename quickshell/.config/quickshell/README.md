# Quickshell

Status bar, app launcher, power menu, and notifications for Hyprland.

## Setup

Install this directory as `~/.config/quickshell`. Hyprland starts it with
`qs --no-duplicate`; use the same command to start it manually.

Requires Quickshell with Qt Quick Controls, Layouts, and Wayland support,
Hyprland, and a session D-Bus connection. Arch's `quickshell` package includes
the Qt dependencies.

| Feature | Dependencies |
| --- | --- |
| Audio | PipeWire and WirePlumber |
| Brightness | `brightnessctl`, `udevadm`, and backlight permissions |
| Network | Bash, `ip`, `awk`; NetworkManager for Wi-Fi controls |
| Battery | UPower |
| Power actions | systemd |
| Script notifications | `notify-send` |

Stop dunst with `pkill -x dunst` if it is already handling notifications.

## Controls

| Action | Control |
| --- | --- |
| App launcher | Alt+D, or right-click the bar's power button |
| Searchable power menu | Alt+0 |
| Power buttons | Left-click the bar's power button |
| Select / open / close | Arrows / Enter / Escape |
| Month / year calendar | Left / right-click the clock |
| Notification action / dismiss | Left or middle-click |
| Clear notifications | Right-click a notification |

## Customize

Edit [Theme.qml](Theme.qml) for fonts, colors, layout, and notification settings.
Changes reload automatically. Set `menu.terminalCommand` for your terminal.

Preferred fonts: **Maple Mono NF** for the bar/calendar, **GeistMono Nerd Font
Mono** for menus, and **BlexMono Nerd Font Mono** for notifications. Installed
fallbacks are selected automatically; icons work best with a Nerd Font.
Font installation is separate from `make hyprland`.
