pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.utils

Singleton {
    id: root

    // {
    //     device: string,
    //     type: "wifi" | "ethernet" | "wireguard" | "happ",
    //     connected: "connected" | "connecting" | "disconnected" | "disabled", // "disabled" is only for type === "wifi"
    //     connectionId: string | null,
    //     icon: string,
    // }[]
    property list<var> connections: []

    readonly property var defaultWireguardConnection: ({
            device: "wg0",
            type: "wireguard",
            connected: "disconnected",
            connectionId: "2f855659-d150-4e15-9fc1-e308c23dccb9",
            icon: Icons.assetIconUrl("network-wireguard-disconnected")
        })
    readonly property var defaultHappConnection: ({
            device: "happ-xray",
            type: "happ",
            connected: "disconnected",
            connectionId: null,
            icon: Icons.assetIconUrl("network-happ-disconnected")
        })

    Process {
        id: monitorProcess
        running: true
        command: ["nmcli", "monitor"]

        onStarted: {
            console.info(`Network: nmcli monitor started`);
            reconnectTimer.stop();
        }

        onExited: exitCode => { // qmllint disable signal-handler-parameters
            console.warn(`Network: nmcli monitor exited with code ${exitCode}`);
            reconnectTimer.start();
        }

        stdout: SplitParser {
            onRead: refreshTimer.restart()
        }
    }

    Process {
        id: refreshProcess
        running: true
        command: ["nmcli", "-t", "-f", "TYPE,DEVICE,STATE,CON-UUID", "d", "status"]

        stdout: StdioCollector {
            onStreamFinished: {
                let hasWireguard = false;
                let hasHapp = false;
                const connections = [];

                for (const line of text.split("\n")) {
                    const [rawType, device, rawStatus, connectionId = null] = line.split(":");

                    const type = {
                        wifi: "wifi",
                        ethernet: "ethernet",
                        wireguard: "wireguard",
                        tun: device?.startsWith("happ-") && "happ"
                    }[rawType];

                    if (!device || !type || !rawStatus)
                        continue;

                    hasWireguard = hasWireguard || type === "wireguard";
                    hasHapp = hasHapp || type === "happ";

                    let status;
                    if (rawStatus.startsWith("connected"))
                        status = "connected";
                    else if (rawStatus.startsWith("connecting"))
                        status = "connecting";
                    else if (rawStatus.startsWith("disconnected") || type !== "wifi")
                        status = "disconnected";
                    else
                        status = "disabled";

                    const icon = Icons.assetIconUrl(`network-${type}-${status}`);

                    connections.push({
                        device,
                        type,
                        status,
                        connectionId,
                        icon
                    });
                }

                if (!hasWireguard)
                    connections.push(root.defaultWireguardConnection);
                if (!hasHapp)
                    connections.push(root.defaultHappConnection);

                const typeOrder = {
                    wifi: 0,
                    ethernet: 1,
                    wireguard: 2,
                    happ: 3
                };

                connections.sort((a, b) => {
                    const aString = `${typeOrder[a.type]}${a.device}`;
                    const bString = `${typeOrder[b.type]}${b.device}`;
                    return aString.localeCompare(bString);
                });
                root.connections = connections;
            }
        }
    }

    Timer {
        id: reconnectTimer
        interval: 1000
        onTriggered: {
            refreshProcess.running = true;
            monitorProcess.running = true;
        }
    }

    Timer {
        id: refreshTimer
        interval: 200
        onTriggered: refreshProcess.running = true
    }

    function toggleConnection(connection: var): void {
        switch (connection.type) {
        case "wifi":
            if (connection.status === "connected")
                Quickshell.execDetached(["nmcli", "radio", "wifi", "off"]);
            else
                Quickshell.execDetached(["nmcli", "radio", "wifi", "on"]);
            break;
        case "ethernet":
        case "wireguard":
            if (connection.connectionId && connection.status === "connected")
                Quickshell.execDetached(["nmcli", "connection", "down", connection.connectionId]);
            else if (connection.connectionId)
                Quickshell.execDetached(["nmcli", "connection", "up", connection.connectionId]);
            break;
        }
    }
}
