import Quickshell
import QtQuick
import qs.services

BarButton {
    icon: TlpService.icon
    onMainAction: TlpService.nextProfile()
    onSecondaryAction: Quickshell.execDetached("missioncenter")
}
