import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: osd
    visible: shown
    anchors { bottom: true }
    margins { bottom: 54 }
    implicitWidth: 264
    implicitHeight: 68
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay

    property int pct: 0
    property bool muted: false
    property string lastStamp: ""
    property bool shown: false

    Process {
        id: pollProc
        command: ["sh", "-c", "[ -f /tmp/windose-vol-osd ] && cat /tmp/windose-vol-osd"]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = text.trim()
                if (!s || s === osd.lastStamp) return
                const first = (osd.lastStamp === "")
                osd.lastStamp = s
                if (first) return
                const parts = s.split(":")
                osd.pct = Math.max(0, Math.min(100, parseInt(parts[1] || "0", 10)))
                osd.muted = (parts[2] === "1")
                osd.shown = true
                hideTimer.restart()
            }
        }
    }

    Timer { interval: 70; running: true; repeat: true; onTriggered: { if (!pollProc.running) pollProc.running = true } }
    Timer { id: hideTimer; interval: 1200; onTriggered: osd.shown = false }

    Rectangle { x: 4; y: 4; width: 260; height: 64; color: "#110620"; opacity: 0.85 }
    Rectangle {
        width: 260; height: 64
        color: "#24163b"
        border.color: osd.muted ? "#4d2f7a" : "#72ecff"
        border.width: 3

        Rectangle {
            x: 3; y: 3; width: parent.width - 6; height: 19
            color: osd.muted ? "#7a2c6b" : "#4d2f7a"
            Text { x: 7; y: 3; text: "VOL.EXE"; color: "#f5ecff"; font { family: "monospace"; bold: true; pixelSize: 10 } }
            Text {
                anchors { right: parent.right; rightMargin: 7; top: parent.top; topMargin: 3 }
                text: osd.muted ? "MUTE" : (osd.pct + "%")
                color: osd.muted ? "#ffe3f7" : "#72ecff"
                font { family: "monospace"; bold: true; pixelSize: 10 }
            }
        }

        Row {
            x: 10; y: 31; spacing: 4
            Repeater {
                model: 20
                delegate: Rectangle {
                    readonly property bool on: !osd.muted && (osd.pct >= (index + 1) * 5)
                    width: 8; height: 22
                    color: on ? (index >= 16 ? "#4d2f7a" : (index >= 10 ? "#72ecff" : "#5d3b91")) : "#180e29"
                    border.color: "#110620"; border.width: 1
                }
            }
        }
    }
}
