import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: configPage

    property alias cfg_iconSize: iconSizeSpin.value
    property double cfg_maxScale: 1.45
    property double cfg_zoomRange: 2.6
    property alias cfg_animDuration: animSpin.value
    property alias cfg_iconSpacing: spacingSpin.value
    property alias cfg_enableBounce: bounceCheck.checked
    property alias cfg_showThumbnails: thumbCheck.checked
    property alias cfg_showOnlyCurrentDesktop: currentDesktopCheck.checked

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: iconSizeSpin
            Kirigami.FormData.label: "Base Icon Size (px):"
            from: 28
            to: 64
            stepSize: 2
        }

        RowLayout {
            Kirigami.FormData.label: "Hover Magnification:"
            QQC2.Slider {
                id: scaleSlider
                from: 1.00
                to: 1.85
                stepSize: 0.02
                value: configPage.cfg_maxScale
                onMoved: configPage.cfg_maxScale = Math.round(value * 100) / 100
            }
            QQC2.Label {
                text: scaleSlider.value <= 1.01 ? "Off (1.00x)" : scaleSlider.value.toFixed(2) + "x"
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Wave Spread Radius:"
            QQC2.Slider {
                id: rangeSlider
                from: 1.5
                to: 4.0
                stepSize: 0.1
                value: configPage.cfg_zoomRange
                onMoved: configPage.cfg_zoomRange = Math.round(value * 10) / 10
            }
            QQC2.Label {
                text: rangeSlider.value.toFixed(1) + " icons"
            }
        }

        QQC2.SpinBox {
            id: animSpin
            Kirigami.FormData.label: "Animation Smoothness (ms):"
            from: 60
            to: 240
            stepSize: 10
        }

        QQC2.SpinBox {
            id: spacingSpin
            Kirigami.FormData.label: "Icon Spacing (px):"
            from: 2
            to: 16
        }

        QQC2.CheckBox {
            id: bounceCheck
            Kirigami.FormData.label: "Launch Animation:"
            text: "Enable macOS launch bounce on click"
        }

        QQC2.CheckBox {
            id: thumbCheck
            Kirigami.FormData.label: "Window Previews:"
            text: "Show live miniature window thumbnail on hover"
        }

        QQC2.CheckBox {
            id: currentDesktopCheck
            Kirigami.FormData.label: "Task Filter:"
            text: "Show only windows from current virtual desktop"
        }
    }
}
