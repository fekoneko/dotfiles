import Quickshell
import QtQuick
import qs.services

BarButton {
    icon: ResoursesService.memoryIcon
    text: ResoursesService.formattedMemoryUsage
    onMainAction: Quickshell.execDetached("missioncenter")
    onSecondaryAction: Quickshell.execDetached("missioncenter")
}
