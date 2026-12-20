import QtQuick
import qs.config
import qs.services
import qs.components
import qs.components.icons

// Power menu: lock, suspend, log out, reboot, power off.
// Arrows or Tab move the selection, Enter runs it, Escape or clicking away closes.
// Clicking a tile runs it straight away.
Item {
    id: root

    property bool shown: false
    property int selectedIndex: 0

    signal closeRequested

    // In display order; the keyboard skips tiles that aren't available.
    readonly property list<PowerTile> tiles: [lockTile, suspendTile, logOutTile, rebootTile, powerOffTile]

    function select(step: int) {
        let index = selectedIndex;
        for (let i = 0; i < tiles.length; i++) {
            index = (index + step + tiles.length) % tiles.length;
            if (tiles[index].available)
                break;
        }
        selectedIndex = index;
    }

    // Closes the menu first, so the island isn't left open behind a lock screen.
    function run(tile: PowerTile) {
        closeRequested();
        Session.perform(tile.action);
    }

    implicitWidth: row.implicitWidth + 2 * Theme.power.padding
    implicitHeight: row.implicitHeight + 2 * Theme.power.padding

    opacity: shown ? 1 : 0
    visible: opacity > 0
    focus: shown

    Behavior on opacity {
        MotionAnimation {
            duration: Theme.motion.fast
        }
    }

    // Every opening starts on the first available action.
    onShownChanged: {
        if (shown) {
            selectedIndex = tiles.length - 1;
            select(1);
            forceActiveFocus();
        }
    }

    Keys.onLeftPressed: select(-1)
    Keys.onRightPressed: select(1)
    Keys.onTabPressed: select(1)
    Keys.onBacktabPressed: select(-1)
    Keys.onReturnPressed: run(tiles[selectedIndex])
    Keys.onEnterPressed: run(tiles[selectedIndex])
    Keys.onEscapePressed: closeRequested()

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.power.spacing

        PowerTile {
            id: lockTile
            action: "lock"
            label: "Lock"
            selected: root.selectedIndex === 0
            onClicked: root.run(lockTile)

            LockIcon {
                width: 14
                height: 16
                color: lockTile.foreground
            }
        }

        PowerTile {
            id: suspendTile
            action: "suspend"
            label: "Suspend"
            selected: root.selectedIndex === 1
            onClicked: root.run(suspendTile)

            MoonIcon {
                width: 16
                height: 16
                color: suspendTile.foreground
            }
        }

        PowerTile {
            id: logOutTile
            action: "logOut"
            label: "Log Out"
            selected: root.selectedIndex === 2
            onClicked: root.run(logOutTile)

            LogoutIcon {
                color: logOutTile.foreground
            }
        }

        PowerTile {
            id: rebootTile
            action: "reboot"
            label: "Reboot"
            selected: root.selectedIndex === 3
            onClicked: root.run(rebootTile)

            RebootIcon {
                color: rebootTile.foreground
            }
        }

        PowerTile {
            id: powerOffTile
            action: "powerOff"
            label: "Power Off"
            selected: root.selectedIndex === 4
            onClicked: root.run(powerOffTile)

            PowerIcon {
                color: powerOffTile.foreground
            }
        }
    }
}
