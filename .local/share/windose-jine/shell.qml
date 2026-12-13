import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: jine
    visible: shown
    anchors { top: true; left: true }
    margins { top: 44; left: 10 }
    implicitWidth: 404
    implicitHeight: 112
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string voiceSfx: home + "/.local/share/ocr-overlay/voice.wav"
    readonly property string tsunSfx: home + "/.local/share/ocr-overlay/tsun.wav"
    readonly property string openSfx: home + "/.local/share/ocr-overlay/clip-open.wav"
    readonly property int holdMs: 2200

    property bool shown: false
    property bool initialized: false
    property string lastStamp: ""
    property string mood: "CALM"
    property string fullMsg: ""
    property int typedCount: 0
    property int ttlLeft: 0
    property string activeVoice: voiceSfx
    property real lastVoiceAt: 0

    function stopAudio() {
        Quickshell.execDetached(["pkill", "-9", "-f", "ocr-overlay/"])
    }

    function showLine(moodName, msg) {
        if (!msg) return
        ttlTimer.stop()
        typeTimer.stop()
        stopAudio()
        mood = moodName || "CALM"
        activeVoice = (mood === "TSUN") ? tsunSfx : voiceSfx
        fullMsg = msg
        typedCount = 0
        ttlLeft = holdMs
        shown = true
        lastVoiceAt = Date.now()
        Quickshell.execDetached(["pw-play", openSfx])
        typeTimer.restart()
    }

    function dismiss() {
        ttlTimer.stop()
        typeTimer.stop()
        stopAudio()
        shown = false
    }

    Process {
        id: pollProc
        command: ["sh", "-c", "[ -f /tmp/windose-jine ] && cat /tmp/windose-jine || echo EMPTY"]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = text.trim()
                if (!jine.initialized) {
                    jine.initialized = true
                    jine.lastStamp = (s === "EMPTY") ? "" : s
                    return
                }
                if (!s || s === "EMPTY" || s === jine.lastStamp) return
                jine.lastStamp = s
                const parts = s.split(":")
                jine.showLine(parts[1] || "CALM", parts.slice(2).join(":"))
            }
        }
    }

    Timer { interval: 80; running: true; repeat: true; onTriggered: { if (!pollProc.running) pollProc.running = true } }

    Timer {
        id: typeTimer
        interval: 42; repeat: true
        onTriggered: {
            if (jine.typedCount >= jine.fullMsg.length) {
                stop()
                jine.ttlLeft = jine.holdMs
                ttlTimer.restart()
                return
            }
            const ch = jine.fullMsg[jine.typedCount]
            jine.typedCount += 1
            const now = Date.now()
            if (ch !== " " && ch !== "\n" && ch !== "." && ch !== "!" && ch !== "?" && (now - jine.lastVoiceAt >= 75)) {
                jine.lastVoiceAt = now
                Quickshell.execDetached(["pw-play", jine.activeVoice])
            }
            if (jine.typedCount >= jine.fullMsg.length) {
                stop()
                jine.ttlLeft = jine.holdMs
                ttlTimer.restart()
            }
        }
    }

    Timer {
        id: ttlTimer
        interval: 50; repeat: true
        onTriggered: {
            jine.ttlLeft -= 50
            if (jine.ttlLeft <= 0) jine.dismiss()
        }
    }

    Rectangle { x: 4; y: 4; width: 400; height: 108; color: "#0c0417"; opacity: 0.88 }
    Rectangle {
        width: 400; height: 108
        color: "#24163b"
        border.color: jine.mood === "TSUN" ? "#4d2f7a" : "#5d3b91"
        border.width: 3

        Rectangle {
            x: 3; y: 3; width: parent.width - 6; height: 20
            color: jine.mood === "TSUN" ? "#7a2c6b" : "#4d2f7a"
            Text { x: 8; y: 3; text: "JINE.EXE  //  KANGEL"; color: "#f5ecff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            Text {
                anchors { right: parent.right; rightMargin: 8; top: parent.top; topMargin: 3 }
                text: Qt.formatDateTime(new Date(), "HH:mm")
                color: "#72ecff"
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
            }
        }

        Rectangle {
            x: 10; y: 29; width: 68; height: 68
            color: "#180e29"
            border.color: "#72ecff"; border.width: 2
            clip: true

            Image {
                x: 2
                y: 2 + ((typeTimer.running && jine.typedCount % 2 === 1) ? -2 : 0)
                width: parent.width - 4
                height: parent.height - 4
                cache: false
                fillMode: Image.PreserveAspectCrop
                smooth: true
                source: "file://" + jine.home + "/.local/share/windose-jine/" + (["calm","tsun","night"].indexOf((jine.mood || "").toLowerCase()) !== -1 ? jine.mood.toLowerCase() : "calm") + ".png"
                verticalAlignment: Image.AlignTop
            }
        }

        Text {
            x: 88; y: 32
            width: 300
            wrapMode: Text.WordWrap
            text: jine.fullMsg.slice(0, jine.typedCount)
            color: "#f5ecff"
            lineHeight: 1.22
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 }
        }

        Rectangle {
            x: 3; y: parent.height - 6
            height: 3
            width: Math.max(0, (parent.width - 6) * (jine.ttlLeft / jine.holdMs))
            color: jine.mood === "TSUN" ? "#4d2f7a" : "#72ecff"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: jine.dismiss()
        }
    }
}
