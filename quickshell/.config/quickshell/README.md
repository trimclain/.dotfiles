# Quickshell

The Hyprland session runs `qs --no-duplicate` for the status bar and desktop
notifications. Other desktop configurations can continue to use dunst.
Only one daemon can own `org.freedesktop.Notifications` on the session bus.
When migrating an existing session, load this shell and stop dunst with
`pkill -x dunst`; Quickshell automatically acquires the notification service.
Future Hyprland sessions start Quickshell without starting dunst.

Requirements:

- Quickshell with Qt Quick, Qt Quick Layouts, and Qt 6 Wayland support. On Arch,
  these Qt dependencies are included by the `quickshell` package.
- Hyprland with `hyprctl` and a session D-Bus connection.
- `notify-send` from `libnotify` for the volume, brightness, and Compose-key
  notifications. The `hyprland` target in `arch.mk` installs it.
- Maple Mono NF for the bar and calendar (`make maple-mono`).
- BlexMono Nerd Font Mono for notifications (`getnf -i IBMPlexMono`). The full
  Arch setup already installs both font families.

Customize the groups in `Theme.qml`:

- `palette`: shared colors used by the bar and calendar.
- `bar`: widget colors, typography, dimensions, workspace and tray sizing,
  tooltips, clock format, scroll increments, and the temperature warning threshold.
- `calendar`: colors, typography, month/year popup sizing, grid spacing, and
  today's highlight. Its font family follows the bar unless overridden.
- `notifications`: colors, fonts, dimensions, screen corner and offsets, icons,
  progress bars, action styling, timeouts, and mouse controls.

Quickshell reloads the configuration automatically when the file changes.

Notifications match `dunst/.config/dunst/dunstrc`: `#15181A` backgrounds, white
text and progress bars, `#9399b2` frames (`#900000` for critical alerts), and
centered BlexMono Nerd Font Mono 12 text. Cards fit their contents up to 400×300
pixels inside a two-pixel frame, with ten-pixel padding, ten-pixel rounded
corners, and five-pixel gaps. The stack appears at the top right of the mouse's
monitor, offset by 10×40 pixels. Scroll to read long cards or an overflowing stack.

- Left or middle click invokes the default action (or the sole action) and
  closes the card, including resident notifications. When there are multiple
  actions without a default, clicking reveals an inline action chooser.
  Notifications without actions are dismissed immediately.
- Right click clears all cards. There are no app-name headers or close buttons.
- Normal notifications expire after ten seconds unless the sender specifies
  another timeout. Critical alerts default to no timeout. A sender's explicit
  timeout takes precedence. Hovering does not pause expiry, matching dunst's
  default `pause_on_mouse_over = false`.
- Critical alerts sort ahead of normal and low-priority notifications. Duplicate
  notifications stack into one card with a count.
- Images, body markup, hyperlinks, and progress hints are supported.
- Active notifications survive shell reloads. There is no notification history
  or do-not-disturb control.

The volume and brightness scripts send `x-dunst-stack-tag` hints so repeated
updates replace their own card, including identical updates at volume limits.
Quickshell also accepts `x-canonical-private-synchronous` and standard protocol
replacement IDs. Tags are scoped to the sending application. Standard ID
replacements restart expiry when notification properties change.

Quick checks:

```sh
notify-send 'Notifications' 'A normal notification'
notify-send -u critical 'Critical notification' 'Dismiss me manually'
notify-send -a volume-control -h string:x-dunst-stack-tag:volume-control \
    -h int:value:65 -t 1500 'Volume: 65%'
notify-send -A open=Open 'Action test' 'Click Open to print the action key'
```
