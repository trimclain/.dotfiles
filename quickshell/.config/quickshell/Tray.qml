/*
System Requirements:
  Optional:
    - network-manager-applet (nm-applet --indicator), or other tray-enabled
      applications — supply icons; the tray hides when empty.
*/

import QtQuick
import qs
import Quickshell
import Quickshell.Services.SystemTray

Rectangle {
    id: tray
    visible: icons.childrenRect.width > 0
    implicitWidth: icons.implicitWidth + 2 * Theme.bar.trayPadding
    implicitHeight: Theme.bar.pillHeight
    radius: Theme.bar.pillCornerRadius
    color: Theme.bar.surface

    Row {
        id: icons
        anchors.centerIn: parent
        spacing: Theme.bar.traySpacing

        Repeater {
            model: SystemTray.items

            delegate: MouseArea {
                id: button
                required property SystemTrayItem modelData
                width: Theme.bar.trayIconSize
                height: Theme.bar.trayIconSize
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
                    sourceSize.width: Theme.bar.trayIconSize
                    sourceSize.height: Theme.bar.trayIconSize
                }

                QsMenuAnchor {
                    id: menu
                    menu: button.modelData.menu
                    anchor.item: button
                    // Native metadata exposes Edges::Flags without its enum conversion.
                    anchor.edges: Edges.Bottom // qmllint disable incompatible-type
                    anchor.gravity: Edges.Bottom // qmllint disable incompatible-type
                }
            }
        }
    }
}
