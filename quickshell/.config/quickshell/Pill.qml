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
    property int padding: 8
    property int contentWidth: label.implicitWidth
    property string help: ""
    signal pressedButton(int button)
    signal scrolled(int steps)

    implicitWidth: contentWidth + 2 * padding
    implicitHeight: 24
    radius: height / 2
    color: Theme.surface

    Text {
        id: label
        anchors.centerIn: parent
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.pixelSize: 13
        font.letterSpacing: 0.2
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
        interval: 700
        onTriggered: tooltip.visible = pointer.containsMouse && pill.help !== ""
    }

    PopupWindow {
        id: tooltip

        anchor.item: pill
        anchor.rect.width: pill.width
        anchor.rect.height: pill.height + 8
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.adjustment: PopupAdjustment.SlideX
        implicitWidth: Math.ceil(Math.min(helpText.implicitWidth, 300)) + 28
        implicitHeight: helpText.implicitHeight + 14
        color: "transparent"
        mask: Region {}

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            radius: 8
            color: Theme.surface
            border.color: Theme.border

            Text {
                id: helpText
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                anchors.topMargin: 7
                anchors.bottomMargin: 7
                text: pill.help
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: 13
            }
        }
    }
}
