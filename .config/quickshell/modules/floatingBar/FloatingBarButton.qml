pragma ComponentBehavior: Bound

import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.themes

Loader {
    id: root
    opacity: showOnChange ? 0 : maxOpacity
    active: !showOnChange
    visible: active

    enum Variant {
        Default,
        Selected,
        Dimmed,
        Transparent
    }

    property int variant: FloatingBarButton.Variant.Default
    property bool showOnChange: false
    property real showTimeout: 1000
    property string icon
    property real iconSize: root.icon ? FloatingBarTheme.iconSize : 0
    property string text
    property string secondaryText
    property string hoverText
    property real maxTextWidth: 150
    property real leftPadding: 7
    property real rightPadding: 7
    property real maxOpacity: 1
    property bool actionsEnabled: false

    onTextChanged: showOnChange && brieflyShow()
    onIconChanged: showOnChange && brieflyShow()

    signal mainAction
    signal secondaryAction

    function brieflyShow() {
        showTimer.restart();
    }

    sourceComponent: Rectangle {
        implicitHeight: FloatingBarTheme.height
        color: "transparent"

        implicitWidth: {
            let contentWidth = root.icon ? iconImage.implicitSize : 0;
            contentWidth += root.text ? textItem.contentWidth : 0;
            contentWidth += root.secondaryText ? secondaryTextItem.contentWidth : 0;
            let gap = (root.icon ? 4 : 0) + (root.text ? 4 : 0) + (root.secondaryText ? 4 : 0);
            gap = Math.max(gap - 4, 0);

            return contentWidth + gap + root.leftPadding + root.rightPadding;
        }

        HoverHandler {
            id: hoverHandler
            enabled: root.actionsEnabled || root.hoverText
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            id: mainTapHandler
            enabled: root.actionsEnabled
            acceptedButtons: Qt.LeftButton
            onTapped: root.mainAction()
        }

        TapHandler {
            id: secondaryTapHandler
            enabled: root.actionsEnabled
            acceptedButtons: Qt.RightButton
            onTapped: root.secondaryAction()
        }

        RectangularShadow {
            anchors.fill: parent
            offset.y: 1
            color: FloatingBarTheme.shadowColor
            opacity: FloatingBarTheme.shadowOpacity
            radius: 4
        }

        Rectangle {
            anchors.fill: parent
            color: {
                if (root.variant === FloatingBarButton.Variant.Transparent)
                    return "transparent";
                if (mainTapHandler.pressed || secondaryTapHandler.pressed)
                    return FloatingBarTheme.bgPressedColor;
                if (root.variant === FloatingBarButton.Variant.Selected)
                    return FloatingBarTheme.bgSelectedColor;
                if (hoverHandler.hovered)
                    return FloatingBarTheme.bgHoverColor;
                return FloatingBarTheme.bgColor;
            }
            opacity: {
                if (mainTapHandler.pressed || secondaryTapHandler.pressed)
                    return FloatingBarTheme.bgPressedOpacity;
                if (root.variant === FloatingBarButton.Variant.Selected)
                    return FloatingBarTheme.bgSelectedOpacity;
                if (hoverHandler.hovered)
                    return FloatingBarTheme.bgHoverOpacity;
                return FloatingBarTheme.bgOpacity;
            }
            border.color: {
                if (root.variant === FloatingBarButton.Variant.Dimmed)
                    return FloatingBarTheme.bdDimmedColor;
                return FloatingBarTheme.bdColor;
            }
            border.width: {
                if (root.variant === FloatingBarButton.Variant.Transparent)
                    return 0;
                return 1;
            }
            radius: 3

            Behavior on color {
                ColorAnimation {
                    duration: FloatingBarTheme.animationDurationShort
                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: FloatingBarTheme.animationDurationShort
                }
            }
        }

        FlexboxLayout {
            id: layout
            anchors.fill: parent
            anchors.leftMargin: root.leftPadding
            alignItems: FlexboxLayout.AlignCenter
            gap: 4

            IconImage {
                id: iconImage
                visible: !!root.icon
                implicitSize: root.iconSize
                source: root.icon
                opacity: FloatingBarTheme.fgOpacity
            }

            Rectangle {
                Layout.fillWidth: true
                height: FloatingBarTheme.height
                color: "transparent"

                FlexboxLayout {
                    visible: !!root.text || !!root.secondaryText
                    height: FloatingBarTheme.height
                    justifyContent: FlexboxLayout.JustifyCenter
                    alignItems: FlexboxLayout.AlignCenter
                    gap: 4
                    opacity: hoverHandler.hovered ? 0 : 1

                    Rectangle {
                        visible: !!root.text
                        implicitWidth: textItem.contentWidth
                        implicitHeight: textItem.contentHeight
                        color: "transparent"

                        Text {
                            id: textItem
                            text: root.text
                            textFormat: Text.PlainText
                            maximumLineCount: 1
                            color: FloatingBarTheme.fgColor
                            opacity: FloatingBarTheme.fgOpacity
                            font.pixelSize: FloatingBarTheme.fontSize
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                            width: root.secondaryText ? root.maxTextWidth / 2 : root.maxTextWidth
                        }
                    }

                    Rectangle {
                        visible: !!root.secondaryText
                        implicitWidth: secondaryTextItem.contentWidth
                        implicitHeight: secondaryTextItem.contentHeight
                        color: "transparent"

                        Text {
                            id: secondaryTextItem
                            text: root.secondaryText
                            textFormat: Text.PlainText
                            maximumLineCount: 1
                            color: FloatingBarTheme.fgColor
                            opacity: FloatingBarTheme.fgOpacity
                            font.pixelSize: FloatingBarTheme.fontSize
                            font.weight: Font.Normal
                            elide: Text.ElideRight
                            width: root.text ? root.maxTextWidth / 2 : root.maxTextWidth
                        }
                    }

                    Behavior on opacity {
                        NumberAnimation {
                            duration: FloatingBarTheme.animationDurationShort
                        }
                    }
                }

                Text {
                    visible: !!root.hoverText
                    anchors.fill: parent
                    anchors.leftMargin: !!root.text && !!root.secondaryText ? -2 : 0
                    anchors.rightMargin: root.rightPadding - anchors.leftMargin
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: root.hoverText
                    textFormat: Text.PlainText
                    maximumLineCount: 1
                    color: FloatingBarTheme.fgColor
                    opacity: hoverHandler.hovered ? FloatingBarTheme.fgOpacity : 0
                    font.pixelSize: FloatingBarTheme.fontSize
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                    width: root.maxTextWidth

                    Behavior on opacity {
                        NumberAnimation {
                            duration: FloatingBarTheme.animationDurationShort
                        }
                    }
                }
            }
        }
    }

    Timer {
        id: showTimer
        interval: blockShowTimer.running ? 0 : root.showTimeout
        onRunningChanged: root.opacity = running ? root.maxOpacity : 0
    }

    Timer {
        // Block showing right after component creation even if change events are emitted
        id: blockShowTimer
        interval: 100
        running: true
    }

    Behavior on opacity {
        NumberAnimation {
            duration: FloatingBarTheme.animationDurationShort

            onRunningChanged: {
                if (root.opacity === 0)
                    root.active = running;
            }
        }
    }
}
