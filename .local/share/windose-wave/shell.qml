import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: wave
    visible: true
    anchors { bottom: true; left: true }
    margins { bottom: 44; left: 10 }
    implicitWidth: 280
    implicitHeight: 54
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "windose-wave"
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    property bool playing: false
    property string track: "IDLE // NO STREAM"
    property string theme: "dark"
    property int phase: 0

    readonly property bool isLight: theme === "light"
    readonly property color bg: isLight ? "#fff5fc" : "#180b2b"
    readonly property color acc: isLight ? "#ff3ea5" : "#ff74c6"
    readonly property color acc2: isLight ? "#8a4fff" : "#72ecff"
    readonly property color txt: isLight ? "#36124d" : "#fff0f8"

    Process {
        id: pollProc
        command: ["sh", "-c", "printf '%s|%s|%s\n' \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)\" \"$(playerctl status 2>/dev/null || echo Stopped)\" \"$(playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null || echo 'IDLE // NO STREAM')\""]
        stdout: StdioCollector {
            onStreamFinished: {
                let p = text.trim().split("|")
                if (p.length >= 3) {
                    wave.theme = p[0] || "dark"
                    wave.playing = (p[1] === "Playing")
                    wave.track = p[2] || "IDLE // NO STREAM"
                }
            }
        }
    }

    Timer {
        interval: 95; running: true; repeat: true
        onTriggered: {
            wave.phase += 1
            if (wave.phase % 12 === 0 && !pollProc.running) pollProc.running = true
        }
    }

        Process {
        id: liveThemePoll
        command: ["sh", "-c", "cat ~/.config/windose-theme 2>/dev/null || echo dark"]
        stdout: StdioCollector { onStreamFinished: { let t = text.trim(); if (t && wave.theme !== t) wave.theme = t } }
    }
    Timer { interval: 600; running: true; repeat: true; onTriggered: { if (!liveThemePoll.running) liveThemePoll.running = true } }

    Component.onCompleted: pollProc.running = true

    Rectangle {
        anchors.fill: parent
        color: wave.bg; opacity: 0.90
        border.color: wave.acc; border.width: 2

        Text {
            x: 8; y: 4; width: parent.width - 16; elide: Text.ElideRight
            text: (wave.playing ? "♫ WAVE.EXE: " : "❚❚ WAVE.EXE: ") + wave.track
            color: wave.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 }
        }

        Row {
            anchors { left: parent.left; leftMargin: 8; bottom: parent.bottom; bottomMargin: 6 }
            spacing: 4
            Repeater {
                model: 24
                Rectangle {
                    width: 7
                    height: wave.playing
                        ? Math.max(4, Math.round(14 + 12 * Math.sin(wave.phase * 0.55 + index * 0.7) * Math.cos(wave.phase * 0.25 - index * 0.4)))
                        : 3
                    anchors.bottom: parent.bottom
                    color: index % 2 === 0 ? wave.acc : wave.acc2
                    Behavior on height { NumberAnimation { duration: 85 } }
                }
            }
        }
    }
}
