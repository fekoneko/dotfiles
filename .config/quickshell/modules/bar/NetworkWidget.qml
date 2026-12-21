import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import qs.services

Repeater {
    // Use device as a key to avoid needlessly recreating components
    model: NetworkService.connections.map(c => c.device)

    BarButton {
        id: barButton
        icon: connection.icon
        onMainAction: {
            switch (connection.type) {
            case "wifi":
            case "ethernet":
            case "wireguard":
                NetworkService.toggleConnection(connection);
                break;
            case "happ":
                Quickshell.execDetached(["gtk-launch", "Happ"]);
                break;
            }
        }

        onSecondaryAction: {
            switch (connection.type) {
            case "wifi":
            case "ethernet":
                Quickshell.execDetached(["foot", "nmtui"]);
                break;
            case "wireguard":
                const scriptPath = Quickshell.shellPath("assets/scripts/set-wg-ignored-ips.sh");
                Quickshell.execDetached(["foot", scriptPath]);
                break;
            case "happ":
                MenuService.showMenuById("Happ");
                break;
            }
        }

        required property string modelData
        property var connection: NetworkService.connections.find(c => c.device === modelData)
    }
}
