pragma ComponentBehavior: Bound

/*
Desktop notification service and popup stack for the Hyprland shell.

System Requirements:
  - Quickshell with notification services and Qt 6 Wayland support (qt6-wayland)
  - A session D-Bus connection with org.freedesktop.Notifications available
  - Hyprland and hyprctl for mouse-monitor selection when followMouse is enabled
  - Optional: notify-send (libnotify) for sending notifications from scripts
*/

import QtQuick
import qs
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

Scope {
    id: root

    required property ShellScreen fallbackScreen
    property var entries: []
    property point cursorPosition: Qt.point(0, 0)
    readonly property ShellScreen targetScreen: (Theme.notifications.followMouse ? Quickshell.screens.find(screen =>
        cursorPosition.x >= screen.x && cursorPosition.x < screen.x + screen.width
        && cursorPosition.y >= screen.y && cursorPosition.y < screen.y + screen.height) : null) ?? fallbackScreen

    function dismissAll(): void {
        // Dismissal changes the model, so iterate a snapshot.
        for (const notification of server.trackedNotifications.values.slice())
            notification.dismiss();
    }

    // Keep a display entry alive when its notification is replaced. The
    // protocol object can change without destroying the card or its window.
    Component {
        id: entryComponent

        Scope {
            id: entry
            property Notification notification
            property int duplicateCount: 1
            property int orderId

            Connections {
                target: entry.notification
                function onClosed() {
                    root.entries = root.entries.filter(item => item !== entry);
                    entry.destroy();
                }
            }
        }
    }

    NotificationServer {
        id: server
        actionsSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        keepOnReload: Theme.notifications.keepOnReload

        onNotification: notification => {
            // These hints let OSD senders replace a card without persisting IDs
            // that become stale when the notification daemon restarts.
            const tag = notification.hints["x-dunst-stack-tag"]
                ?? notification.hints["x-canonical-private-synchronous"];
            let duplicate = false;
            const existing = root.entries.find(entry => {
                const old = entry.notification;
                const oldTag = old.hints["x-dunst-stack-tag"]
                    ?? old.hints["x-canonical-private-synchronous"];
                duplicate = Theme.notifications.stackDuplicates && !tag && !oldTag && old.appName === notification.appName
                    && old.summary === notification.summary && old.body === notification.body
                    && old.appIcon === notification.appIcon && old.image === notification.image
                    && old.urgency === notification.urgency;
                return old.appName === notification.appName && ((tag && oldTag === tag) || duplicate);
            });
            notification.tracked = true;
            if (existing) {
                const old = existing.notification;
                existing.duplicateCount = duplicate ? existing.duplicateCount + 1 : 1;
                existing.notification = notification;
                old.dismiss();
            } else {
                const entry = entryComponent.createObject(root, {
                    notification: notification,
                    orderId: notification.id
                });
                root.entries = [...root.entries, entry];
            }
            if (Theme.notifications.followMouse && !cursorQuery.running)
                cursorQuery.running = true;
        }
    }

    Process {
        id: cursorQuery
        command: ["hyprctl", "cursorpos", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const cursor = JSON.parse(text);
                    root.cursorPosition = Qt.point(cursor.x, cursor.y);
                } catch (error) {
                    console.warn("Could not locate notification monitor:", error);
                }
            }
        }
    }

    // Quickshell selects a concrete window backend at runtime.
    PanelWindow { // qmllint disable uncreatable-type
        id: popup
        screen: root.targetScreen
        visible: root.entries.length > 0
        anchors.top: Theme.notifications.corner === Qt.TopLeftCorner || Theme.notifications.corner === Qt.TopRightCorner
        anchors.bottom: Theme.notifications.corner === Qt.BottomLeftCorner || Theme.notifications.corner === Qt.BottomRightCorner
        anchors.left: Theme.notifications.corner === Qt.TopLeftCorner || Theme.notifications.corner === Qt.BottomLeftCorner
        anchors.right: Theme.notifications.corner === Qt.TopRightCorner || Theme.notifications.corner === Qt.BottomRightCorner
        margins.top: Theme.notifications.offsetY
        margins.bottom: Theme.notifications.offsetY
        margins.left: Theme.notifications.offsetX
        margins.right: Theme.notifications.offsetX
        implicitWidth: Math.min(Theme.notifications.maximumWidth + 2 * Theme.notifications.frameWidth,
            Math.max(1, (screen?.width ?? 0) - margins.right - Theme.notifications.screenMargin),
            Math.max(1, ...stack.children.map(child => child.implicitWidth)))
        implicitHeight: Math.min(stack.implicitHeight,
            Math.max(1, (screen?.height ?? 0) - margins.top - Theme.notifications.screenMargin))
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-notifications"
        color: "transparent"

        Flickable {
            anchors.fill: parent
            contentHeight: stack.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            acceptedButtons: Qt.NoButton

            Column {
                id: stack
                width: parent.width
                spacing: Theme.notifications.gap

                Repeater {
                    model: ScriptModel {
                        values: root.entries.slice().sort((a, b) =>
                            (Theme.notifications.sortByUrgency ? b.notification.urgency - a.notification.urgency : 0)
                            || a.orderId - b.orderId)
                    }

                    NotificationCard {
                        required property var modelData
                        notification: modelData.notification
                        duplicateCount: modelData.duplicateCount
                        width: stack.width
                        onDismissAll: root.dismissAll()
                        onNotificationUpdated: {
                            if (Theme.notifications.followMouse && !cursorQuery.running)
                                cursorQuery.running = true;
                        }
                    }
                }
            }
        }
    }
}
