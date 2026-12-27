import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_active: active.checked
    property alias cfg_overWidgets: overWidgets.checked
    property alias cfg_fineSteps: fineSteps.checked
    property alias cfg_reverse: reverse.checked
    property alias cfg_showIcon: showIcon.checked

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: active
            Kirigami.FormData.label: i18n("Mouse wheel:")
            text: i18n("Scroll anywhere on the panel to change the volume")
        }
        QQC2.CheckBox {
            id: overWidgets
            enabled: active.checked
            text: i18n("Also over widgets that use the wheel themselves")
        }
        QQC2.CheckBox {
            id: reverse
            text: i18n("Reverse the scroll direction")
        }
        QQC2.CheckBox {
            id: fineSteps
            text: i18n("Change by 1% at a time")
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Otherwise each notch changes the volume by the same amount as your keyboard's volume keys. Hold Shift for 1%.")
        }

        QQC2.CheckBox {
            id: showIcon
            Kirigami.FormData.label: i18n("Panel icon:")
            text: i18n("Show icon in panel")
        }
        QQC2.Label {
            visible: !showIcon.checked
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("While hidden, the widget takes no space and scrolling still works. Enter the panel's Edit Mode to see it again.")
        }
    }
}
