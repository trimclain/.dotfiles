pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell with Quickshell.Services.Notifications and Qt Quick Layouts
  - BlexMono Nerd Font Mono (Nerd Fonts: IBMPlexMono), as configured in Theme.qml
*/

import QtQuick
import qs
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications

Rectangle {
    id: card

    required property Notification notification
    property int duplicateCount: 1
    property bool actionsExpanded: false
    signal dismissAll()
    signal notificationUpdated()

    // Even identical OSD updates need a fresh lifetime when the protocol
    // object changes while this card stays alive.
    onNotificationChanged: Qt.callLater(refresh)

    readonly property color foreground: Theme.notifications.foreground
    readonly property string fontFamily: Theme.notifications.fontFamily
    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    // Quickshell 0.3.2 exposes the protocol timeout in milliseconds.
    readonly property real timeout: notification.expireTimeout >= 0 ? notification.expireTimeout
        : critical ? Theme.notifications.criticalTimeout : Theme.notifications.defaultTimeout
    readonly property var progress: notification.hints.value
    readonly property bool hasProgress: Theme.notifications.showProgress && progress !== undefined && Number.isFinite(Number(progress))
    readonly property string icon: notification.image || notification.appIcon
    readonly property string indicators: (Theme.notifications.showDuplicateCount && duplicateCount > 1 ? "(" + duplicateCount + ") " : "")
        + (Theme.notifications.showActionIndicator && notification.actions.length > 0 ? "(A) " : "")

    readonly property real horizontalInset: Theme.notifications.horizontalPadding + border.width
    readonly property real verticalInset: Theme.notifications.verticalPadding + border.width

    implicitWidth: Math.min(Theme.notifications.maximumWidth + 2 * border.width,
        Math.max(hasProgress ? Theme.notifications.progressMinimumWidth : 0, message.implicitWidth) + 2 * horizontalInset)
    implicitHeight: Math.min(Theme.notifications.maximumHeight + 2 * border.width,
        content.implicitHeight + 2 * verticalInset)
    color: Theme.notifications.background
    radius: Theme.notifications.cornerRadius
    border.width: Theme.notifications.frameWidth
    border.color: critical ? Theme.notifications.criticalBorder : Theme.notifications.border

    function invoke(action: NotificationAction): void {
        const resident = notification.resident;
        action.invoke();
        if (resident && Theme.notifications.closeResidentAfterAction)
            notification.dismiss();
    }

    function activate(): void {
        const actions = notification.actions;
        const action = actions.find(action => action.identifier === "default")
            ?? (actions.length === 1 ? actions[0] : null);
        if (action)
            invoke(action);
        else if (actions.length > 0)
            actionsExpanded = !actionsExpanded;
        else
            notification.dismiss();
    }

    function refresh(): void {
        expiry.stop();
        if (timeout > 0 && !(Theme.notifications.pauseOnHover && hover.hovered))
            expiry.start();
        actionsExpanded = false;
        notificationUpdated();
    }

    Timer {
        id: expiry
        interval: Math.max(1, card.timeout)
        running: card.timeout > 0 && !(Theme.notifications.pauseOnHover && hover.hovered)
        onTriggered: card.notification.expire()
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (Theme.notifications.pauseOnHover) {
                if (hovered)
                    expiry.stop();
                else
                    card.refresh();
            }
        }
    }

    Connections {
        target: card.notification
        function onSummaryChanged() { card.refresh(); }
        function onBodyChanged() { card.refresh(); }
        function onHintsChanged() { card.refresh(); }
        function onExpireTimeoutChanged() { card.refresh(); }
        function onUrgencyChanged() { card.refresh(); }
        function onActionsChanged() { card.refresh(); }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Theme.notifications.actionMouseButtons | Theme.notifications.dismissAllMouseButtons
        onClicked: mouse => {
            if (mouse.button & Theme.notifications.dismissAllMouseButtons)
                card.dismissAll();
            else
                card.activate();
        }
    }

    Flickable {
        anchors.fill: parent
        anchors.leftMargin: card.horizontalInset
        anchors.rightMargin: card.horizontalInset
        anchors.topMargin: card.verticalInset
        anchors.bottomMargin: card.verticalInset
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        acceptedButtons: Qt.NoButton

        ColumnLayout {
            id: content
            width: parent.width
            spacing: Theme.notifications.contentSpacing

            RowLayout {
                id: message
                Layout.fillWidth: true
                spacing: Theme.notifications.iconSpacing

                Image {
                    visible: Theme.notifications.showIcons && card.icon !== ""
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: Math.max(Theme.notifications.minimumIconSize, Math.min(Theme.notifications.maximumIconSize, implicitWidth))
                    Layout.preferredHeight: Math.max(Theme.notifications.minimumIconSize, Math.min(Theme.notifications.maximumIconSize, implicitHeight))
                    source: !card.icon ? "" : /^(\/|file:|image:)/.test(card.icon)
                        ? card.icon : Quickshell.iconPath(card.icon)
                    sourceSize.width: Theme.notifications.maximumIconSize
                    sourceSize.height: Theme.notifications.maximumIconSize
                    fillMode: Image.PreserveAspectFit
                }

                Text {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    text: (card.indicators + (Theme.notifications.boldSummary ? "<b>" : "")
                        + card.notification.summary + (Theme.notifications.boldSummary ? "</b>" : "")
                        + (card.notification.body ? "\n" + card.notification.body : ""))
                        .replace(/\r?\n/g, "<br>")
                    textFormat: Text.StyledText
                    wrapMode: Text.Wrap
                    horizontalAlignment: Theme.notifications.textAlignment
                    color: card.foreground
                    linkColor: Theme.notifications.link
                    font.family: card.fontFamily
                    font.pointSize: Theme.notifications.fontPointSize
                    onLinkActivated: link => {
                        if (/^(https?:|mailto:)/i.test(link))
                            Qt.openUrlExternally(link);
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.maximumWidth: Theme.notifications.progressMaximumWidth
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: Theme.notifications.progressHeight
                visible: card.hasProgress
                radius: Theme.notifications.progressCornerRadius
                color: Theme.notifications.progressBackground
                border.width: Theme.notifications.progressFrameWidth
                border.color: Theme.notifications.progressBorder
                Rectangle {
                    x: parent.border.width
                    y: parent.border.width
                    width: Math.max(0, parent.width - 2 * parent.border.width) * Math.max(0, Math.min(100, Number(card.progress))) / 100
                    height: Math.max(0, parent.height - 2 * parent.border.width)
                    radius: Math.max(0, parent.radius - parent.border.width)
                    color: Theme.notifications.progressForeground
                }
            }

            // Dunst opens a menu when there is no default action. Keep that
            // choice in the card instead of showing buttons on every alert.
            Flow {
                Layout.fillWidth: true
                spacing: Theme.notifications.actionSpacing
                visible: card.actionsExpanded

                Repeater {
                    model: card.notification.actions
                    Rectangle {
                        id: actionButton
                        required property NotificationAction modelData
                        width: Math.min(actionText.implicitWidth + 2 * Theme.notifications.actionHorizontalPadding, content.width)
                        height: actionText.implicitHeight + 2 * Theme.notifications.actionVerticalPadding
                        radius: Theme.notifications.actionCornerRadius
                        color: actionMouse.containsMouse ? Theme.notifications.actionHoverBackground : Theme.notifications.actionBackground
                        border.width: Theme.notifications.actionFrameWidth
                        border.color: card.border.color

                        Text {
                            id: actionText
                            anchors.fill: parent
                            anchors.leftMargin: Theme.notifications.actionHorizontalPadding
                            anchors.rightMargin: Theme.notifications.actionHorizontalPadding
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: actionButton.modelData.text
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: actionMouse.containsMouse ? Theme.notifications.actionHoverForeground : Theme.notifications.actionForeground
                            font.family: card.fontFamily
                            font.pointSize: Theme.notifications.fontPointSize
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: card.invoke(actionButton.modelData)
                        }
                    }
                }
            }
        }
    }
}
