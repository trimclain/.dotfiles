import QtQuick
import QtQuick.Controls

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
    color: "#1e1e2e"

    Text {
        id: label
        anchors.centerIn: parent
        color: "#cdd6f4"
        font.family: "Maple Mono NF"
        font.pixelSize: 13
        font.letterSpacing: 0.2
        textFormat: Text.PlainText
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        hoverEnabled: pill.help !== ""
        onClicked: mouse => pill.pressedButton(mouse.button)
        onWheel: wheel => {
            if (wheel.angleDelta.y)
                pill.scrolled(wheel.angleDelta.y / 120 > 0 ? 1 : -1);
        }
    }

    ToolTip.visible: pointer.containsMouse
    ToolTip.delay: 700
    ToolTip.text: help
}
