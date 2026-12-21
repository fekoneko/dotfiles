pragma Singleton

import Quickshell
import qs.services

Singleton {
    readonly property string imGroup: {
        return {
            0: "English",
            1: "Russian",
            2: "Japanese"
        }[NiriService.keyboardLayout] ?? "";
    }

    readonly property string imGroupShort: {
        return {
            "English": "en",
            "Russian": "ru",
            "Japanese": "ja"
        }[imGroup] ?? "";
    }

    onImGroupChanged: {
        Quickshell.execDetached(["fcitx5-remote", "-g", imGroup]);
    }
}
