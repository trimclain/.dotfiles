pragma ComponentBehavior: Bound

/*
System Requirements:
  - Quickshell and Qt Quick (qt6-declarative)
*/

import QtQuick
import qs
import Quickshell

Rectangle {
    id: pill

    property alias text: label.text
    property alias foreground: label.color
    property int padding: Theme.bar.pillPadding
    property int contentWidth: label.implicitWidth
    property string help: ""
    signal pressedButton(int button)
    signal scrolled(int steps)

    implicitWidth: contentWidth + 2 * padding
    implicitHeight: Theme.bar.pillHeight
    radius: Theme.bar.pillCornerRadius
    color: Theme.bar.surface

    Text {
        id: label
        anchors.centerIn: parent
        color: Theme.bar.foreground
        font.family: Theme.bar.fontFamily
        font.pixelSize: Theme.bar.fontPixelSize
        font.letterSpacing: Theme.bar.letterSpacing
        textFormat: Text.PlainText
    }

    MouseArea {
        id: pointer

        function dismissTooltip(): void {
            tooltipDelay.stop();
            tooltip.visible = false;
        }

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        hoverEnabled: pill.help !== ""
        onEntered: tooltipDelay.restart()
        onExited: dismissTooltip()
        onPressed: dismissTooltip()
        onClicked: mouse => pill.pressedButton(mouse.button)
        onWheel: wheel => {
            if (wheel.angleDelta.y)
                pill.scrolled(wheel.angleDelta.y / 120 > 0 ? 1 : -1);
        }
    }

    Timer {
        id: tooltipDelay
        interval: Theme.bar.tooltipDelay
        onTriggered: tooltip.visible = pointer.containsMouse && pill.help !== ""
    }

    PopupWindow {
        id: tooltip

        anchor.item: pill
        anchor.rect.width: pill.width
        anchor.rect.height: pill.height + Theme.bar.tooltipGap
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.adjustment: PopupAdjustment.SlideX
        implicitWidth: Math.ceil(Math.min(helpText.implicitWidth, Theme.bar.tooltipMaximumWidth))
            + 2 * (Theme.bar.tooltipHorizontalPadding + Theme.bar.tooltipScreenMargin)
        implicitHeight: helpText.implicitHeight + 2 * Theme.bar.tooltipVerticalPadding
        color: "transparent"
        mask: Region {}

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: Theme.bar.tooltipScreenMargin
            anchors.rightMargin: Theme.bar.tooltipScreenMargin
            radius: Theme.bar.tooltipCornerRadius
            color: Theme.bar.tooltipBackground
            border.width: Theme.bar.tooltipFrameWidth
            border.color: Theme.bar.tooltipBorder

            Text {
                id: helpText
                anchors.fill: parent
                anchors.leftMargin: Theme.bar.tooltipHorizontalPadding
                anchors.rightMargin: Theme.bar.tooltipHorizontalPadding
                anchors.topMargin: Theme.bar.tooltipVerticalPadding
                anchors.bottomMargin: Theme.bar.tooltipVerticalPadding
                text: pill.help
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                color: Theme.bar.tooltipForeground
                font.family: Theme.bar.fontFamily
                font.pixelSize: Theme.bar.fontPixelSize
            }
        }
    }
}
