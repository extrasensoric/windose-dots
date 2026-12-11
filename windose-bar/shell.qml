import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.SystemTray
import QtQuick

PanelWindow {
    id: bar
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 30
    exclusionMode: ExclusionMode.Auto
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string wsSfx: home + "/.local/share/ocr-overlay/ws.wav"
    readonly property string voiceSfx: home + "/.local/share/ocr-overlay/voice.wav"
    readonly property string tsunSfx: home + "/.local/share/ocr-overlay/tsun.wav"
    readonly property string slamSfx: home + "/.local/share/ocr-overlay/slam.wav"
    readonly property string hoverSfx: home + "/.local/share/ocr-overlay/hover.wav"
    readonly property string menuBin: home + "/.local/bin/app-menu"
    readonly property string powerQml: home + "/.local/share/windose-power/shell.qml"

    property string theme: "light"
    readonly property bool isNight: theme === "dark"

    property string fullMsg: "я уже работаю!"
    property string activeVoice: voiceSfx
    property string vol: "--%"
    property string clockTime: ""
    property string clockDate: ""
    property string kbd: "EN"
    property string mprisText: ""
    property bool mprisPlaying: false
    property int activeWs: 1
    property var occupied: ({})
    property string winTitle: "WINDOSE.EXE"
    property string lastBusyStamp: ""
    property int shakeStep: 0
    property real shakeX: 0
    property real shakeY: 0
    property bool cracked: false
    property int typedCount: 0

    function refreshHypr() {
        if (!wsProc.running) wsProc.running = true
        if (!actProc.running) actProc.running = true
        if (!kbdProc.running) kbdProc.running = true
    }

    function triggerAngry(mode) {
        const tsun = (mode === "CLOSE" || mode === "WARN")
        if (mode === "CLOSE") {
            fullMsg = "будешь знать как дерзить! (＞﹏＜)"
            Quickshell.execDetached(["pw-play", slamSfx])
        } else if (mode === "WARN") {
            fullMsg = "дурак, хватит! (⁄ ⁄>⁄ ▽ ⁄<⁄ ⁄)"
        } else {
            fullMsg = "я уже работаю!"
        }
        activeVoice = tsun ? tsunSfx : voiceSfx
        shakeStep = (mode === "CLOSE") ? 14 : 10
        cracked = true
        typedCount = 0
        crackCanvas.requestPaint()
        shakeTimer.restart()
        typeTimer.stop()
        bubbleHide.stop()
    }

    Process {
        id: themePoll
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo light"]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim()
                if (t && t !== bar.theme) bar.theme = t
            }
        }
    }

    Process {
        id: busyProc
        command: ["sh", "-c", "[ -f /tmp/windose-menu-busy ] && cat /tmp/windose-menu-busy"]
        stdout: StdioCollector {
            onStreamFinished: {
                const stamp = text.trim()
                if (!stamp || stamp === bar.lastBusyStamp) return
                const first = (bar.lastBusyStamp === "")
                bar.lastBusyStamp = stamp
                const mode = stamp.split(":")[1] || "BUSY"
                if (!first) bar.triggerAngry(mode)
            }
        }
    }

    Timer { interval: 100; running: true; repeat: true; onTriggered: { if (!busyProc.running) busyProc.running = true; if (!themePoll.running) themePoll.running = true } }

    Timer {
        id: shakeTimer
        interval: 26; repeat: true
        onTriggered: {
            bar.shakeStep -= 1
            if (bar.shakeStep <= 0) {
                stop(); bar.shakeX = 0; bar.shakeY = 0
                typeTimer.restart()
                return
            }
            bar.shakeX = (bar.shakeStep % 2 === 0 ? 1 : -1) * 3
            bar.shakeY = (bar.shakeStep % 3 === 0 ? 1 : -1) * 1.5
        }
    }

    Timer {
        id: typeTimer
        interval: 46; repeat: true
        onTriggered: {
            if (bar.typedCount >= bar.fullMsg.length) { stop(); bubbleHide.restart(); return }
            const ch = bar.fullMsg[bar.typedCount]
            bar.typedCount += 1
            if (ch !== " " && bar.typedCount % 2 === 1) Quickshell.execDetached(["pw-play", bar.activeVoice])
        }
    }

    Timer {
        id: bubbleHide
        interval: 1700
        onTriggered: { bar.typedCount = 0; bar.cracked = false; crackCanvas.requestPaint() }
    }

    Process {
        id: mprisProc
        command: ["sh", "-c", "playerctl status 2>/dev/null; echo '---'; playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("---")
                const st = (parts[0] || "").trim()
                const meta = (parts[1] || "").replace(/\s+/g, " ").trim()
                if (!st || st === "Stopped" || !meta) {
                    bar.mprisText = ""
                    bar.mprisPlaying = false
                } else {
                    bar.mprisPlaying = (st === "Playing")
                    bar.mprisText = meta
                }
            }
        }
    }

    Process {
        id: kbdProc
        command: ["sh", "-c", "hyprctl devices -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const kbs = JSON.parse(text).keyboards || []
                    const kb = kbs.find(k => k.main) || kbs[0]
                    bar.kbd = /rus/i.test((kb && kb.active_keymap) || "") ? "RU" : "EN"
                } catch (e) {}
            }
        }
    }

    Process {
        id: volProc
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: line => {
                const m = line.match(/([0-9.]+)/)
                if (!m) return
                bar.vol = line.includes("MUTED") ? "MUTE" : (Math.round(parseFloat(m[1]) * 100) + "%")
            }
        }
    }

    Process {
        id: wsProc
        command: ["sh", "-c", "hyprctl workspaces -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const arr = JSON.parse(text), map = {}
                    for (const w of arr) if (w.windows > 0) map[w.id] = true
                    bar.occupied = map
                } catch (e) {}
            }
        }
    }

    Process {
        id: actProc
        command: ["sh", "-c", "hyprctl activeworkspace -j; echo '---'; hyprctl activewindow -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("---")
                try { const aw = JSON.parse(parts[0]); if (aw.id) bar.activeWs = aw.id } catch (e) {}
                try {
                    const win = JSON.parse(parts[1] || "{}")
                    const raw = (win.title || win.class || "").replace(/\s+/g, " ").trim()
                    const t = raw || "WINDOSE.EXE"
                    bar.winTitle = t.length > 36 ? (t.slice(0, 35) + "…") : t
                } catch (e) { bar.winTitle = "WINDOSE.EXE" }
            }
        }
    }

    Connections { target: Hyprland; function onRawEvent(ev) { bar.refreshHypr() } }

    Timer {
        interval: 600; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            const now = new Date()
            bar.clockTime = Qt.formatDateTime(now, "HH:mm")
            bar.clockDate = Qt.formatDateTime(now, "dd.MM")
            if (!volProc.running) volProc.running = true
            if (!mprisProc.running) mprisProc.running = true
            bar.refreshHypr()
        }
    }

    // Нижний тонкий пиксельный бар в стиле референса
    Rectangle {
        anchors.fill: parent
        color: bar.isNight ? "#1a0d2e" : "#180e29"
        // Верхний пиксельный бордер
        Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top } height: 2; color: bar.isNight ? "#5d3b91" : "#4a2a75" }
        Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 2 } height: 1; color: bar.isNight ? "#361e5c" : "#7b52ab" }

        Row {
            anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter; verticalCenterOffset: 1 }
            spacing: 6

            // Кнопка ПУСК с пиксельными крылышками (WINDOSE)
            Item {
                width: 96; height: 21
                Rectangle {
                    x: (startMa.pressed ? 1 : 0) + bar.shakeX
                    y: (startMa.pressed ? 1 : 0) + bar.shakeY
                    width: 96; height: 21
                    color: bar.cracked ? "#ff3b8d" : (startMa.containsMouse ? "#ff94d4" : "#ff74c6")
                    border.color: bar.isNight ? "#f5ecff" : "#4a2a75"; border.width: 2

                    Text {
                        anchors.centerIn: parent
                        text: "ʚ♡ɞ WINDOSE"
                        color: "#140824"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                    }
                    Canvas {
                        id: crackCanvas; anchors.fill: parent
                        onPaint: {
                            const c = getContext("2d"); c.clearRect(0, 0, width, height)
                            if (!bar.cracked) return
                            const pts = [[16,2],[20,6],[18,10],[24,14],[72,2],[68,8],[74,12]]
                            for (let i = 0; i < pts.length; i++) {
                                c.fillStyle = "#140824"; c.fillRect(pts[i][0], pts[i][1], 4, 2)
                                c.fillStyle = "#7b52ab"; c.fillRect(pts[i][0], pts[i][1] + 2, 2, 2)
                            }
}
}
}
MouseArea {
id: startMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: Quickshell.execDetached([bar.menuBin])
}
}
// Облачко реплики при спаме по WINDOSE
Rectangle {
visible: bar.typedCount > 0
width: msgTxt.implicitWidth + 12; height: 20
color: bar.isNight ? "#24163b" : "#24163b"
border.color: "#ff74c6"; border.width: 2
Text {
id: msgTxt; anchors.centerIn: parent
text: bar.fullMsg.slice(0, bar.typedCount)
color: bar.isNight ? "#f5ecff" : "#4a2a75"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
}
}
// Мелкие сердечки-воркспейсы 1..5 как на референсе
Row {
anchors.verticalCenter: parent.verticalCenter
spacing: 4
Repeater {
model: 5
delegate: Item {
readonly property int wsNum: index + 1
readonly property bool act: bar.activeWs === wsNum
readonly property bool has: !!bar.occupied[wsNum]
width: 20; height: 20
Rectangle {
anchors.fill: parent
color: act ? (bar.isNight ? "#362059" : "#7b52ab") : "transparent"
border.color: act ? "#ff74c6" : (wsMa.containsMouse ? "#5d3b91" : "transparent")
border.width: 1
Text {
anchors.centerIn: parent
text: (act || has) ? "♥" : "♡"
color: act ? "#ff3b8d" : (has ? "#ff74c6" : (bar.isNight ? "#8a6eb5" : "#5d3b91"))
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
}
}
MouseArea {
id: wsMa
anchors.fill: parent
hoverEnabled: true
cursorShape: Qt.PointingHandCursor
onClicked: {
Quickshell.execDetached(["pw-play", bar.wsSfx])
Hyprland.dispatch("workspace " + wsNum)
bar.refreshHypr()
}
}
}
}
}
}
// Центральный компактный заголовок активного окна
Rectangle {
anchors { centerIn: parent; verticalCenterOffset: 1 }
width: Math.min(300, titleTxt.implicitWidth + 20); height: 20
color: bar.isNight ? "#24163b" : "#24163b"
border.color: bar.isNight ? "#4a2a75" : "#5d3b91"; border.width: 1
Text {
id: titleTxt; anchors.centerIn: parent
text: bar.winTitle
color: bar.isNight ? "#dfd1f5" : "#4a2a75"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
}
}
// Правый блок: компактные кнопки в линию + двухстрочные часы
Row {
anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter; verticalCenterOffset: 1 }
spacing: 4
// Мини-плеер (компактный)
Rectangle {
visible: bar.mprisText !== ""
height: 21
width: mprisRow.implicitWidth + 10
color: bar.isNight ? "#24163b" : "#24163b"
border.color: bar.mprisPlaying ? "#ff74c6" : (bar.isNight ? "#4a2a75" : "#5d3b91")
border.width: 1
Row {
id: mprisRow
anchors.centerIn: parent
spacing: 5
Text {
text: "⏮"; color: prevMa.containsMouse ? "#ff4da6" : "#8a6eb5"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
MouseArea {
id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: { Quickshell.execDetached(["playerctl", "previous"]); mprisProc.running = true }
}
}
Text {
text: bar.mprisPlaying ? "⏸" : "▶"
color: playMa.containsMouse ? "#72ecff" : "#ff4da6"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
MouseArea {
id: playMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: { Quickshell.execDetached(["playerctl", "play-pause"]); mprisProc.running = true }
}
}
Text {
text: "⏭"; color: nextMa.containsMouse ? "#ff4da6" : "#8a6eb5"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
MouseArea {
id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: { Quickshell.execDetached(["playerctl", "next"]); mprisProc.running = true }
}
}
Item {
id: marqueeBox
width: Math.min(155, mprisFullTxt.implicitWidth)
height: 18; clip: true
property real scrollOffset: 0
readonly property real overflow: Math.max(0, mprisFullTxt.implicitWidth - width)
Text {
id: mprisFullTxt
x: -marqueeBox.scrollOffset
anchors.verticalCenter: parent.verticalCenter
text: "♪ " + bar.mprisText
color: titleMa.containsMouse ? "#ff74c6" : (bar.isNight ? "#72ecff" : "#4a2a75")
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
}
Timer {
interval: 30; running: titleMa.containsMouse && marqueeBox.overflow > 0; repeat: true
onTriggered: {
marqueeBox.scrollOffset += 1.2
if (marqueeBox.scrollOffset > marqueeBox.overflow + 24) marqueeBox.scrollOffset = -12
}
}
MouseArea {
id: titleMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onExited: marqueeBox.scrollOffset = 0
onClicked: Quickshell.execDetached([bar.home + "/.local/bin/windose-player-toggle"])
}
}
}
}
// Системный трей
Row {
spacing: 3
visible: SystemTray.items.values.length > 0
Repeater {
model: SystemTray.items
delegate: Rectangle {
required property SystemTrayItem modelData
width: 21; height: 21
color: trayMa.containsMouse ? "#362059" : (bar.isNight ? "#24163b" : "#2a1945")
border.color: trayMa.containsMouse ? "#ff74c6" : (bar.isNight ? "#4a2a75" : "#5d3b91")
border.width: 1
Image { anchors.centerIn: parent; width: 14; height: 14; source: modelData.icon; smooth: true }
MouseArea {
id: trayMa; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
onClicked: mouse => { if (mouse.button === Qt.RightButton) modelData.secondaryActivate(); else modelData.activate() }
}
}
}
}
// Раскладка EN/RU
Rectangle {
width: 28; height: 21
color: bar.isNight ? "#24163b" : "#24163b"
border.color: bar.isNight ? "#4a2a75" : "#5d3b91"; border.width: 1
Text {
anchors.centerIn: parent; text: bar.kbd
color: bar.kbd === "RU" ? "#ff74c6" : (bar.isNight ? "#72ecff" : "#72ecff")
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
}
}
// Звук
Rectangle {
width: 58; height: 21
color: bar.isNight ? "#24163b" : "#24163b"
border.color: bar.isNight ? "#4a2a75" : "#5d3b91"; border.width: 1
Text {
anchors.centerIn: parent
text: (bar.vol === "MUTE" ? "🔇" : "🔊") + bar.vol
color: bar.vol === "MUTE" ? "#ff3b8d" : (bar.isNight ? "#f5ecff" : "#4a2a75")
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 }
}
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: { Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]); volProc.running = true }
onWheel: e => {
Quickshell.execDetached(["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", e.angleDelta.y > 0 ? "5%+" : "5%-"])
volProc.running = true
}
}
}
// Настройки ⚙
Rectangle {
width: 22; height: 21
color: setMa.containsMouse ? "#72ecff" : (bar.isNight ? "#24163b" : "#132c3d")
border.color: bar.isNight ? "#4a2a75" : "#4a2a75"; border.width: 1
Text {
anchors.centerIn: parent; text: "⚙"
color: setMa.containsMouse ? "#140824" : (bar.isNight ? "#72ecff" : "#4a2a75")
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
MouseArea {
id: setMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onEntered: Quickshell.execDetached(["pw-play", bar.hoverSfx])
onClicked: Quickshell.execDetached(["setsid", "-f", "qs", "-p", bar.home + "/.local/share/windose-settings/shell.qml"])
}
}
// Выход ×
Rectangle {
width: 22; height: 21
color: pwrMa.containsMouse ? "#ff3b8d" : "#ff74c6"
border.color: bar.isNight ? "#4a2a75" : "#4a2a75"; border.width: 1
Text {
anchors.centerIn: parent; text: "×"
color: "#140824"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
}
MouseArea {
id: pwrMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onEntered: Quickshell.execDetached(["pw-play", bar.hoverSfx])
onClicked: Quickshell.execDetached(["qs", "-p", bar.powerQml])
}
}
// Двухстрочные часы и дата как на скриншоте
Rectangle {
width: 48; height: 21
color: bar.isNight ? "#24163b" : "#24163b"
border.color: bar.isNight ? "#4a2a75" : "#5d3b91"; border.width: 1
Column {
anchors.centerIn: parent
spacing: -2
Text {
anchors.horizontalCenter: parent.horizontalCenter
text: bar.clockTime
color: bar.isNight ? "#f5ecff" : "#4a2a75"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 }
}
Text {
anchors.horizontalCenter: parent.horizontalCenter
text: bar.clockDate
color: bar.isNight ? "#9c82c4" : "#5d3b91"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 8 }
}
}
}
}
}
}
