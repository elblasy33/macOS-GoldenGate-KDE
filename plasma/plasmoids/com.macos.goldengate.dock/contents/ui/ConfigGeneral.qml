import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: configPage

    property alias cfg_iconSize: iconSizeSpin.value
    property double cfg_maxScale: 1.42
    property alias cfg_iconSpacing: spacingSpin.value
    property alias cfg_enableBounce: bounceCheck.checked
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
                to: 1.80
                stepSize: 0.02
                value: configPage.cfg_maxScale
                onMoved: configPage.cfg_maxScale = Math.round(value * 100) / 100
            }
            QQC2.Label {
                text: scaleSlider.value <= 1.01 ? "Off (1.00x)" : scaleSlider.value.toFixed(2) + "x"
            }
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
            id: currentDesktopCheck
            Kirigami.FormData.label: "Task Filter:"
            text: "Show only windows from current virtual desktop"
        }
    }
}
