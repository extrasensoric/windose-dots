import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: mix
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-mixer"
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region { item: card }

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"
    property int sinkVol: 50
    property bool sinkMute: false
    property int srcVol: 80
    property bool srcMute: false
    property var sinks: []
    property var srcs: []
    property string defSink: ""
    property string defSrc: ""
    property real lastTick: 0
    function playVolTick() { let now = Date.now(); if (now - mix.lastTick >= 65) { mix.lastTick = now; Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"]) } }

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color bg: isLight ? "#fff5fc" : (isDusk ? "#24123b" : "#180b2b")
    readonly property color itemBg: isLight ? "#ffe8f6" : (isDusk ? "#321a52" : "#22103d")
    readonly property color hdr: isLight ? "#ff74c6" : (isDusk ? "#6b329c" : "#3d186e")
    readonly property color acc: isLight ? "#ff3ea5" : (isDusk ? "#ff94c8" : "#f498cc")
    readonly property color acc2: isLight ? "#8a4fff" : (isDusk ? "#ffc478" : "#72ecff")
    readonly property color txt: isLight ? "#36124d" : "#fff0f8"
    readonly property color sub: isLight ? "#7a4499" : "#b896d4"

    Process {
        id: statProc
        command: [mix.home + "/.local/bin/windose-audio-ctl", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = text.trim().split("\n")
                if (lines.length === 0) return
                let head = lines[0].split("|")
                if (head.length >= 5) {
                    mix.theme = head[0] || "dark"
                    mix.sinkVol = parseInt(head[1]) || 0
                    mix.sinkMute = (head[2] === "1")
                    mix.srcVol = parseInt(head[3]) || 0
                    mix.srcMute = (head[4] === "1")
                }
                let sList = []; let mList = []
                for (let i = 1; i < lines.length; i++) {
                    let p = lines[i].split("|")
                    if (p[0] === "SINK" && p[1]) sList.push(p[1])
                    else if (p[0] === "SRC" && p[1]) mList.push(p[1])
                    else if (p[0] === "DEF_SINK") mix.defSink = p[1] || ""
                    else if (p[0] === "DEF_SRC") mix.defSrc = p[1] || ""
                }
                mix.sinks = sList
                mix.srcs = mList
            }
        }
    }

    function shortDev(name) {
        if (!name) return "Устройство"
        let clean = name.replace(/^alsa_output\.|^alsa_input\.|^bluez_output\.|\.analog-stereo|\.hdmi-stereo/g, "")
        return clean.length > 34 ? clean.slice(0, 34) + "…" : clean
    }

        Process {
        id: liveThemePoll
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); if (sp[0] && mix.theme !== sp[0]) mix.theme = sp[0]; if (sp[1]) mix.lang = sp[1] } }
    }
    Timer { interval: 600; running: true; repeat: true; onTriggered: { if (!liveThemePoll.running) liveThemePoll.running = true } }

    Component.onCompleted: statProc.running = true

    // Вылетает прямо над кнопкой VOL в правом нижнем углу
    Rectangle {
        id: card
        x: Math.max(20, mix.width - width - 392)
        y: Math.max(40, mix.height - height - 46)
        width: 340
        height: 256 + (mix.sinks.length + mix.srcs.length) * 26
        color: mix.bg; border.color: mix.acc; border.width: 2

        // Шапка
        Rectangle {
            x: 2; y: 2; width: parent.width - 4; height: 24; color: mix.hdr
            Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "🔊 AUDIO // MIXER.EXE"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            Rectangle {
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                width: 16; height: 16; color: "#ff5c8a"
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
            }
        }

        Column {
            x: 12; y: 34; width: parent.width - 24; spacing: 10

            // 1. Динамики / Наушники
            Rectangle {
                width: parent.width; height: 64; color: mix.itemBg; border.color: mix.hdr; border.width: 1
                Column {
                    anchors { fill: parent; margins: 8 } spacing: 6
                    Item {
                        width: parent.width; height: 18
                        Text { text: mix.sinkMute ? "🔇 Динамики (MUTE)" : "🔊 Динамики: " + mix.sinkVol + "%"; color: mix.sinkMute ? "#ff5c8a" : mix.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Rectangle {
                            anchors.right: parent.right; width: 54; height: 18; color: mix.sinkMute ? "#ff5c8a" : mix.bg; border.color: mix.acc; border.width: 1
                            Text { anchors.centerIn: parent; text: mix.sinkMute ? "UNMUTE" : "MUTE"; color: mix.sinkMute ? "#140824" : mix.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]); statProc.running = true } }
                        }
                    }
                    // Кликабельная полоса громкости
                    Rectangle {
                        id: sBar
                        width: parent.width; height: 16; color: mix.bg; border.color: mix.acc; border.width: 1
                        Rectangle { width: Math.max(0, Math.min(parent.width - 4, (parent.width - 4) * (mix.sinkVol / 100))); height: 12; x: 2; y: 2; color: mix.sinkMute ? "#ff5c8a" : mix.acc }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            function apply(mx) {
                                let pct = Math.max(0, Math.min(100, Math.round((mx / sBar.width) * 100)))
                                mix.sinkVol = pct
                                Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (pct / 100).toFixed(2)])
                            }
                            onPressed: (m) => apply(m.x)
                            onPositionChanged: (m) => { if (pressed) apply(m.x) }
                            onReleased: Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"])
                        }
                    }
                }
            }

            // 2. Микрофон
            Rectangle {
                width: parent.width; height: 64; color: mix.itemBg; border.color: mix.hdr; border.width: 1
                Column {
                    anchors { fill: parent; margins: 8 } spacing: 6
                    Item {
                        width: parent.width; height: 18
                        Text { text: mix.srcMute ? "🎙 Микрофон (MUTE)" : "🎤 Микрофон: " + mix.srcVol + "%"; color: mix.srcMute ? "#ff5c8a" : mix.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Rectangle {
                            anchors.right: parent.right; width: 54; height: 18; color: mix.srcMute ? "#ff5c8a" : mix.bg; border.color: mix.acc2; border.width: 1
                            Text { anchors.centerIn: parent; text: mix.srcMute ? "UNMUTE" : "MUTE"; color: mix.srcMute ? "#140824" : mix.acc2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]); statProc.running = true } }
                        }
                    }
                    Rectangle {
                        id: mBar
                        width: parent.width; height: 16; color: mix.bg; border.color: mix.acc2; border.width: 1
                        Rectangle { width: Math.max(0, Math.min(parent.width - 4, (parent.width - 4) * (mix.srcVol / 100))); height: 12; x: 2; y: 2; color: mix.srcMute ? "#ff5c8a" : mix.acc2 }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            function apply(mx) {
                                let pct = Math.max(0, Math.min(100, Math.round((mx / mBar.width) * 100)))
                                mix.srcVol = pct
                                Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", (pct / 100).toFixed(2)])
                            }
                            onPressed: (m) => apply(m.x)
                            onPositionChanged: (m) => { if (pressed) apply(m.x) }
                            onReleased: Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"])
                        }
                    }
                }
            }

            // 3. Выбор устройства вывода
            Text { text: "🎧 Выход звука (клик для переключения):"; color: mix.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            Repeater {
                model: mix.sinks
                Rectangle {
                    width: parent.width; height: 22; color: modelData === mix.defSink ? mix.acc : mix.itemBg; border.color: mix.hdr; border.width: 1
                    Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: (modelData === mix.defSink ? "● " : "○ ") + mix.shortDev(modelData); color: modelData === mix.defSink ? "#140824" : mix.txt; font { family: "JetBrainsMono Nerd Font"; bold: modelData === mix.defSink; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Quickshell.execDetached([mix.home + "/.local/bin/windose-audio-ctl", "set-sink", modelData]); mix.defSink = modelData } }
}
}
// 4. Выбор микрофона
Text { text: "🎤 Вход (микрофон):"; color: mix.acc2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
Repeater {
model: mix.srcs
Rectangle {
width: parent.width; height: 22; color: modelData === mix.defSrc ? mix.acc2 : mix.itemBg; border.color: mix.hdr; border.width: 1
Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: (modelData === mix.defSrc ? "● " : "○ ") + mix.shortDev(modelData); color: modelData === mix.defSrc ? "#140824" : mix.txt; font { family: "JetBrainsMono Nerd Font"; bold: modelData === mix.defSrc; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Quickshell.execDetached([mix.home + "/.local/bin/windose-audio-ctl", "set-src", modelData]); mix.defSrc = modelData } }
}
}
}
}
}
