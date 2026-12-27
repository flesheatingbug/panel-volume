// The only file that uses Plasma's private volume module. It is loaded with a
// Loader, so if the module is missing or changes, the widget says so instead of
// failing to load.
import QtQuick
import org.kde.plasma.private.volume

Item {
    readonly property var sink: PreferredDevice.sink
    // "auto_null" is the dummy output that exists when there is no sound device.
    readonly property bool hasSink: !!sink && sink.name !== "auto_null"
    readonly property int percent: hasSink ? Math.round(sink.volume / PulseAudio.NormalVolume * 100) : 0
    readonly property bool muted: hasSink && sink.muted
    readonly property string deviceName: hasSink ? (sink.description || sink.name || "") : ""
    readonly property int maximumPercent: config.raiseMaximumVolume ? 150 : 100

    GlobalConfig { id: config }

    // These do the same as the keyboard's volume keys, so Plasma applies its own
    // step size and maximum, and shows its volume pop-up.
    function step(up, small) {
        if (small) {
            up ? GlobalService.volumeUpSmall() : GlobalService.volumeDownSmall();
        } else {
            up ? GlobalService.volumeUp() : GlobalService.volumeDown();
        }
    }

    function setPercent(value) {
        if (!hasSink) {
            return;
        }
        const wanted = Math.max(0, Math.min(maximumPercent, value));
        sink.volume = Math.round(wanted / 100 * PulseAudio.NormalVolume);
        if (wanted > 0) {
            sink.muted = false;
        }
    }

    function toggleMute() {
        if (hasSink) {
            sink.muted = !sink.muted;
        }
    }
}
