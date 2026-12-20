import Quickshell
import QtQuick
import qs.services

BarButton {
    icon: ResoursesService.cpuIcon
    text: ResoursesService.formattedCpuUsage
    onMainAction: Quickshell.execDetached("missioncenter")
    onSecondaryAction: Quickshell.execDetached("missioncenter")
}
