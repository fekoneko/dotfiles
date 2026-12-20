pragma Singleton

import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    enum Profile {
        PowerSaver = 0,
        Balanced = 1,
        Performance = 2
    }

    property int profile: TlpService.Profile.Balanced

    readonly property string icon: {
        switch (profile) {
        case TlpService.Profile.PowerSaver:
            return Icons.assetIconUrl("tlp-power-saver");
        case TlpService.Profile.Balanced:
            return Icons.assetIconUrl("tlp-balanced");
        case TlpService.Profile.Performance:
            return Icons.assetIconUrl("tlp-performance");
        }
    }

    Process {
        command: ["tlpctl", "get"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                root.profile = root.profileFromString(line);
            }
        }
    }

    Process {
        command: ["dbus-monitor", "--system" //
            , "path=/org/freedesktop/UPower/PowerProfiles," + //
            "interface=org.freedesktop.DBus.Properties," + //
            "member=PropertiesChanged"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                const regexp = /^ *variant *string *"(power-saver|balanced|performance)"$/;
                const profile = line.match(regexp)?.[1];
                if (!profile)
                    return;

                root.profile = root.profileFromString(profile);
            }
        }
    }

    function profileFromString(profile: string): int {
        return {
            "power-saver": TlpService.Profile.PowerSaver,
            "balanced": TlpService.Profile.Balanced,
            "performance": TlpService.Profile.Performance
        }[profile] ?? TlpService.Profile.Balanced;
    }

    function profileToString(profile: int): string {
        return {
            [TlpService.Profile.PowerSaver]: "power-saver",
            [TlpService.Profile.Balanced]: "balanced",
            [TlpService.Profile.Performance]: "performance"
        }[profile] ?? "balanced";
    }

    function setProfile(profile: int): void {
        Quickshell.execDetached(["tlpctl", profileToString(profile)]);
    }

    function nextProfile(): void {
        setProfile((profile + 1) % 3);
    }
}
