import Quickshell.Services.SystemTray
import QtQuick
import qs.services
import qs.utils

Repeater {
    model: {
        const items = SystemTray.items.values.filter(i => !overrides[i.id]?.hidden);

        return items.sort((left, right) => {
            const leftOrder = overrides[left.id]?.order ?? 0;
            const rightOrder = overrides[right.id]?.order ?? 0;
            return leftOrder - rightOrder;
        });
    }

    readonly property var overrides: {
        "steam": {
            order: 1,
            icon: Icons.assetIconUrl("steam")
        },
        "vesktop_status_icon_1": {
            order: 2,
            icon: Icons.assetIconUrl("discord")
        },
        "parla": {
            order: 3,
            icon: Icons.assetIconUrl("mail")
        },
        "Fcitx": {
            hidden: true
        },
        "Happ": {
            hidden: true
        }
    }

    BarButton {
        icon: overrides[modelData.id]?.icon ?? modelData.icon
        onMainAction: modelData.activate()
        onSecondaryAction: MenuService.showMenu(modelData.menu)

        required property SystemTrayItem modelData
    }
}
