/*
    Panel Volume: scroll the mouse wheel anywhere on the panel to change the volume.

    How it works: an invisible area is placed over the whole panel window. It
    accepts no mouse buttons and doesn't track hovering, so clicks, tooltips and
    drags still reach the widgets underneath. Only the wheel stops there.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration
    readonly property var audio: audioLoader.item

    readonly property bool onPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool editMode: Plasmoid.containment?.corona?.editMode ?? false
    // Hidden unless enabled, but always reachable in Edit Mode and while the popup is open.
    readonly property bool iconShown: !onPanel || cfg.showIcon || editMode || expanded

    readonly property string volumeIcon: {
        if (!audio || !audio.hasSink || audio.muted || audio.percent <= 0) {
            return "audio-volume-muted";
        }
        return audio.percent <= 33 ? "audio-volume-low"
            : audio.percent <= 66 ? "audio-volume-medium" : "audio-volume-high";
    }
    readonly property string volumeText: !audio ? i18n("Plasma's volume control isn't available")
        : !audio.hasSink ? i18n("No sound output found")
        : audio.muted ? i18n("Muted") : i18n("%1%", audio.percent)

    preferredRepresentation: onPanel ? compactRepresentation : fullRepresentation
    Plasmoid.icon: volumeIcon
    // A hidden status removes the widget from the panel's layout, so no gap is left.
    Plasmoid.status: iconShown ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    toolTipMainText: i18n("Panel Volume")
    toolTipSubText: volumeText + "\n" + (cfg.active
        ? i18n("Scroll anywhere on the panel to adjust, middle-click here to mute")
        : i18n("Scrolling on the panel is off, middle-click here to mute"))

    // Wheel movement not yet turned into a step. Touchpads and high-resolution
    // wheels send many small movements; 120 is one notch of a normal wheel.
    property int wheelDelta: 0

    function handleWheel(wheel) {
        let delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : -wheel.angleDelta.x;
        if (wheel.inverted !== cfg.reverse) {
            delta = -delta;
        }
        if ((wheelDelta > 0 && delta < 0) || (wheelDelta < 0 && delta > 0)) {
            wheelDelta = 0;
        }
        wheelDelta += delta;
        const small = cfg.fineSteps || (wheel.modifiers & Qt.ShiftModifier) !== 0;
        while (Math.abs(wheelDelta) >= 120) {
            const up = wheelDelta > 0;
            wheelDelta += up ? -120 : 120;
            audio?.step(up, small);
        }
    }

    Loader {
        id: audioLoader
        source: "AudioBackend.qml"
    }

    // The area that catches the wheel. It follows the widget if it is moved to
    // another panel, and goes away when the widget is removed.
    MouseArea {
        id: catcher
        readonly property bool wanted: root.cfg.active && root.onPanel && !root.editMode && root.audio !== null
        parent: root.Window.window?.contentItem ?? root
        anchors.fill: parent
        // In front of every widget, or behind them all so that a widget with its
        // own wheel action gets the wheel first.
        z: root.cfg.overWidgets ? 1000000 : -1
        visible: wanted
        acceptedButtons: Qt.NoButton
        hoverEnabled: false
        onWheel: wheel => root.handleWheel(wheel)
    }

    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        property bool wasExpanded: false

        Layout.minimumWidth: vertical ? 0 : height
        Layout.maximumWidth: vertical ? Infinity : height
        Layout.minimumHeight: vertical ? width : 0
        Layout.maximumHeight: vertical ? width : Infinity

        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton

        onPressed: wasExpanded = root.expanded
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                root.audio?.toggleMute();
            } else {
                root.expanded = !wasExpanded;
            }
        }
        // Reached when scrolling on the rest of the panel is switched off.
        onWheel: wheel => root.handleWheel(wheel)

        Kirigami.Icon {
            anchors.fill: parent
            source: root.volumeIcon
            active: compact.containsMouse
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 17
        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: implicitHeight
        Layout.maximumHeight: implicitHeight
        spacing: Kirigami.Units.largeSpacing

        RowLayout {
            Layout.fillWidth: true
            PlasmaExtras.Heading {
                Layout.fillWidth: true
                level: 4
                text: i18n("Panel volume")
            }
            PlasmaComponents3.Label {
                text: root.volumeText
                font.bold: true
                visible: root.audio?.hasSink ?? false
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: !(root.audio?.hasSink ?? false)
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: root.volumeText
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.audio?.hasSink ?? false
            PlasmaComponents3.ToolButton {
                icon.name: root.volumeIcon
                display: PlasmaComponents3.AbstractButton.IconOnly
                text: root.audio?.muted ? i18n("Unmute") : i18n("Mute")
                onClicked: root.audio.toggleMute()
            }
            PlasmaComponents3.Slider {
                id: slider
                Layout.fillWidth: true
                from: 0
                to: root.audio?.maximumPercent ?? 100
                stepSize: 1
                onMoved: root.audio.setPercent(Math.round(value))
                // Dragging breaks a plain binding on value, so keep it in step this way.
                Binding on value {
                    when: !slider.pressed
                    restoreMode: Binding.RestoreNone
                    value: root.audio?.percent ?? 0
                }
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: !root.onPanel
            wrapMode: Text.WordWrap
            opacity: 0.7
            text: i18n("Put this widget on a panel to scroll anywhere on that panel.")
        }

        PlasmaComponents3.CheckBox {
            Layout.fillWidth: true
            visible: root.onPanel
            text: i18n("Scroll anywhere on the panel")
            checked: root.cfg.active
            onToggled: root.cfg.active = checked
        }
        PlasmaComponents3.CheckBox {
            Layout.fillWidth: true
            visible: root.onPanel
            text: i18n("Show icon in panel")
            checked: root.cfg.showIcon
            onToggled: root.cfg.showIcon = checked
        }
    }
}
