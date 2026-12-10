/*
System Requirements:
  - Quickshell with the SystemTray module and a session D-Bus
  - QApplication mode for native menus (enabled in shell.qml)
  - StatusNotifierItem-compatible apps, e.g. nm-applet --indicator, to populate the tray
*/

import QtQuick
import qs
import Quickshell
import Quickshell.Services.SystemTray

Rectangle {
    id: tray
    visible: icons.childrenRect.width > 0
    implicitWidth: icons.implicitWidth + 20
    implicitHeight: 24
    radius: height / 2
    color: Theme.surface

    Row {
        id: icons
        anchors.centerIn: parent
        spacing: 5

        Repeater {
            model: SystemTray.items

            delegate: MouseArea {
                id: button
                required property SystemTrayItem modelData
                width: 14
                height: 14
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton) {
                        modelData.secondaryActivate();
                    } else if (modelData.onlyMenu || mouse.button === Qt.RightButton) {
                        if (modelData.hasMenu)
                            menu.open();
                    } else {
                        modelData.activate();
                    }
                }
                onWheel: wheel => button.modelData.scroll(wheel.angleDelta.y || wheel.angleDelta.x, wheel.angleDelta.y === 0)

                Image {
                    anchors.fill: parent
                    source: button.modelData.icon
                    sourceSize.width: 14
                    sourceSize.height: 14
                }

                QsMenuAnchor {
                    id: menu
                    menu: button.modelData.menu
                    anchor.item: button
                    anchor.edges: Edges.Bottom
                    anchor.gravity: Edges.Bottom
                }
            }
        }
    }
}
