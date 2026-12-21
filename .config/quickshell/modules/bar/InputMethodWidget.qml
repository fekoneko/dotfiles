import qs.services
import qs.themes

BarButton {
    text: InputMethodService.imGroupShort
    fontSize: BarTheme.fontSize - 1
    onMainAction: NiriService.nextKeyboardLayout()
    onSecondaryAction: MenuService.showMenuById("Fcitx")
}
