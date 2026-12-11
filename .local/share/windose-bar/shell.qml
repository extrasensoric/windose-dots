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

    property string fullMsg: "я уже работаю!"
    property string activeVoice: voiceSfx
    property string vol: "--%"
    property string clock: ""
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

    Timer { interval: 80; running: true; repeat: true; onTriggered: { if (!busyProc.running) busyProc.running = true } }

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
            if (ch !== " " && bar.typedCount % 2 === 1) Quickshell.execDetached([bar.home + "/.local/bin/windose-sfx", "voice"])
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
                    bar.winTitle = t.length > 34 ? (t.slice(0, 33) + "…") : t
                } catch (e) { bar.winTitle = "WINDOSE.EXE" }
            }
        }
    }

    Connections { target: Hyprland; function onRawEvent(ev) { bar.refreshHypr() } }

    Timer {
        interval: 600; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            bar.clock = Qt.formatDateTime(new Date(), "HH:mm\ndd.MM.yy")
            if (!volProc.running) volProc.running = true
            if (!mprisProc.running) mprisProc.running = true
            bar.refreshHypr()
        }
    }

    // Основной ретро-бар WINDOSE (пастельный сиреневый с 3D-бортами)
    Rectangle {
        anchors.fill: parent
        color: "#180e29"
        // Верхний белый блик
        Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top } height: 2; color: "#7b52ab" }
        // Нижняя двойная пиксельная тень
        Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 2; color: "#f5ecff" }
        Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 2 } height: 2; color: "#9c76c7" }

        Row {
            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
            spacing: 6

            // Кнопка ПУСК (WINDOSE)
            Item {
                width: 78; height: 26
                Rectangle {
                    x: (startMa.pressed ? 1 : 0) + bar.shakeX
                    y: (startMa.pressed ? 1 : 0) + bar.shakeY
                    width: 78; height: 26
                    color: bar.cracked ? "#ff3b8d" : (startMa.containsMouse ? "#ff94d4" : "#ff74c6")
                    border.color: "#4a2a75"; border.width: 2
                    // 3D-фаска кнопки
                    Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: startMa.pressed ? "#b53678" : "#59244f" }
                    Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: startMa.pressed ? "#b53678" : "#59244f" }
                    Rectangle { x: 2; y: parent.height - 4; width: parent.width - 4; height: 2; color: startMa.pressed ? "#59244f" : "#b53678" }
                    Rectangle { x: parent.width - 4; y: 2; width: 2; height: parent.height - 4; color: startMa.pressed ? "#59244f" : "#b53678" }

                    Canvas {
                        x: 9; y: 8; width: 10; height: 10
                        onPaint: {
                            const c = getContext("2d"), m = [".1.1.", "11111", "11111", ".111.", "..1.."]
                            c.clearRect(0, 0, 10, 10); c.fillStyle = "#f5ecff"
                            for (let r = 0; r < 5; r++) for (let k = 0; k < 5; k++)
                                if (m[r][k] === "1") c.fillRect(k * 2, r * 2, 2, 2)
                        }
                    }
                    Text {
                        x: 25; y: 5
                        text: "WINDOSE"
                        color: "#140824"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                    }
                    Canvas {
                        id: crackCanvas; anchors.fill: parent
                        onPaint: {
const c = getContext("2d"); c.clearRect(0, 0, width, height)
if (!bar.cracked) return
const pts = [[18,2],[22,6],[20,10],[26,14],[24,20],[76,2],[72,8],[78,12],[70,18],[22,6],[32,8]]
for (let i = 0; i < pts.length; i++) {
c.fillStyle = "#f5ecff"; c.fillRect(pts[i][0], pts[i][1], 4, 2)
c.fillStyle = "#7b52ab"; c.fillRect(pts[i][0], pts[i][1] + 2, 2, 2)
}
}
}
}
Timer { id: wheelSfxTimer; interval: 250; repeat: false; onTriggered: Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/audio-volume-change.oga"]) }
MouseArea {
id: startMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: Quickshell.execDetached([bar.menuBin])
}
}
// Облачко реплики при спаме по WINDOSE
Rectangle {
visible: bar.typedCount > 0
width: msgTxt.implicitWidth + 16; height: 24
color: "#24163b"; border.color: "#ff74c6"; border.width: 2
Text {
id: msgTxt; anchors.centerIn: parent
text: bar.fullMsg.slice(0, bar.typedCount)
color: "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
}
// Пиксельный разделитель
Rectangle { width: 2; height: 22; anchors.verticalCenter: parent.verticalCenter; color: "#9c76c7" }
Rectangle { width: 2; height: 22; anchors.verticalCenter: parent.verticalCenter; color: "#7b52ab" }
// Воркспейсы в виде 3D-клавиш Win95
Repeater {
model: 5
delegate: Item {
readonly property bool act: bar.activeWs === (index + 1)
readonly property bool has: !!bar.occupied[index + 1]
width: 28; height: 26
Rectangle {
x: (wsMa.pressed || act) ? 1 : 0; y: (wsMa.pressed || act) ? 1 : 0
width: 28; height: 26
color: act ? "#008ca8" : (wsMa.containsMouse ? "#362059" : "#1f1235")
border.color: "#4a2a75"; border.width: 2
// Фаска: у активного воркспейса вдавлена внутрь
Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: act ? "#4eb8cc" : "#7b52ab" }
Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: act ? "#4eb8cc" : "#7b52ab" }
Rectangle {
visible: has && !act; width: 4; height: 4
anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 3 }
color: "#ff4da6"
}
Text {
anchors.centerIn: parent; anchors.verticalCenterOffset: has && !act ? -1 : 0
text: index + 1
color: "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
}
MouseArea {
id: wsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: {
Quickshell.execDetached([bar.home + "/.local/bin/windose-sfx", "ws"])
Quickshell.execDetached(["hyprctl", "dispatch", "workspace", String(index + 1)])
bar.refreshHypr()
}
}
}
}
}
// Центральное "утопленное" окно заголовка активной программы
Rectangle {
anchors.centerIn: parent
width: Math.min(340, titleTxt.implicitWidth + 28); height: 25
color: "#24163b"
border.color: "#5d3b91"; border.width: 2
Rectangle { x: 0; y: 0; width: parent.width; height: 2; color: "#b388ff" }
Rectangle { x: 0; y: 0; width: 2; height: parent.height; color: "#b388ff" }
Rectangle { x: 0; y: parent.height - 2; width: parent.width; height: 2; color: "#7b52ab" }
Rectangle { x: parent.width - 2; y: 0; width: 2; height: parent.height; color: "#7b52ab" }
Text {
id: titleTxt; anchors.centerIn: parent
text: bar.winTitle
color: "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
}
// Правый блок: Мини-плеер + Трей + EN/RU + VOL + Часы + Кнопка выхода
Row {
anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
spacing: 6
// Мини-плеер (утопленный светлый блок)
Rectangle {
visible: bar.mprisText !== ""
height: 26
width: mprisRow.implicitWidth + 14
color: "#24163b"
border.color: bar.mprisPlaying ? "#ff74c6" : "#5d3b91"
border.width: 2
Rectangle { x: 0; y: 0; width: parent.width; height: 2; color: "#b388ff" }
Rectangle { x: 0; y: 0; width: 2; height: parent.height; color: "#b388ff" }
Row {
id: mprisRow
anchors.centerIn: parent
spacing: 6
Text {
text: "⏮"
color: prevMa.containsMouse ? "#ff4da6" : "#6c489c"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
MouseArea {
id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: { Quickshell.execDetached(["playerctl", "previous"]); mprisProc.running = true }
}
}
Text {
text: bar.mprisPlaying ? "⏸" : "▶"
color: playMa.containsMouse ? "#0099b8" : "#ff4da6"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
MouseArea {
id: playMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: { Quickshell.execDetached(["playerctl", "play-pause"]); mprisProc.running = true }
}
}
Text {
text: "⏭"
color: nextMa.containsMouse ? "#ff4da6" : "#6c489c"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
MouseArea {
id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: { Quickshell.execDetached(["playerctl", "next"]); mprisProc.running = true }
}
}
Item {
id: marqueeBox
width: Math.min(175, mprisFullTxt.implicitWidth)
height: 20
clip: true
property real scrollOffset: 0
readonly property real overflow: Math.max(0, mprisFullTxt.implicitWidth - width)
Text {
id: mprisFullTxt
x: -marqueeBox.scrollOffset
anchors.verticalCenter: parent.verticalCenter
text: "♪ " + bar.mprisText
color: titleMa.containsMouse ? "#ff4da6" : "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
Timer {
interval: 30
running: titleMa.containsMouse && marqueeBox.overflow > 0
repeat: true
onTriggered: {
marqueeBox.scrollOffset += 1.2
if (marqueeBox.scrollOffset > marqueeBox.overflow + 24) {
marqueeBox.scrollOffset = -12
}
}
}
MouseArea {
id: titleMa
anchors.fill: parent
hoverEnabled: true
cursorShape: Qt.PointingHandCursor
onExited: marqueeBox.scrollOffset = 0
onClicked: {
Quickshell.execDetached([bar.home + "/.local/bin/windose-player-toggle"])
}
}
}
}
}
// Системный трей
Row {
spacing: 4
visible: SystemTray.items.values.length > 0
Repeater {
model: SystemTray.items
delegate: Rectangle {
required property SystemTrayItem modelData
width: 26; height: 26
color: trayMa.containsMouse ? "#7b52ab" : "#2a1945"
border.color: trayMa.containsMouse ? "#ff74c6" : "#5d3b91"
border.width: 2
Image {
anchors.centerIn: parent
width: 16; height: 16
source: modelData.icon
smooth: true
}
MouseArea {
id: trayMa
anchors.fill: parent
hoverEnabled: true
acceptedButtons: Qt.LeftButton | Qt.RightButton
cursorShape: Qt.PointingHandCursor
onClicked: mouse => {
if (mouse.button === Qt.RightButton) modelData.secondaryActivate()
else modelData.activate()
}
}
}
}
}
// Раскладка EN / RU
Rectangle {
width: 38; height: 26
color: bar.kbd === "RU" ? "#3b1736" : "#132c3d"
border.color: "#4a2a75"; border.width: 2
Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#7b52ab" }
Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#7b52ab" }
Text {
anchors.centerIn: parent
text: bar.kbd
color: bar.kbd === "RU" ? "#ff74c6" : "#72ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
}
// Громкость
Rectangle {
width: 86; height: 26
color: "#24163b"
border.color: "#5d3b91"; border.width: 2
Rectangle { x: 0; y: 0; width: parent.width; height: 2; color: "#b388ff" }
Rectangle { x: 0; y: 0; width: 2; height: parent.height; color: "#b388ff" }
Text {
anchors.centerIn: parent
text: "VOL " + bar.vol
color: bar.vol === "MUTE" ? "#ff74c6" : "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
acceptedButtons: Qt.LeftButton | Qt.RightButton
onClicked: mouse => {
    if (mouse.button === Qt.RightButton) {
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
        volProc.running = true
    } else {
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/windose-mixer"])
    }
}
onWheel: e => {
Quickshell.execDetached(["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", e.angleDelta.y > 0 ? "5%+" : "5%-"]); wheelSfxTimer.restart()
volProc.running = true
}
}
}
// Часы (утопленный системный трей Win95)
Rectangle {
width: 78; height: 26
color: "#24163b"
border.color: "#5d3b91"; border.width: 2
Rectangle { x: 0; y: 0; width: parent.width; height: 2; color: "#b388ff" }
Rectangle { x: 0; y: 0; width: 2; height: parent.height; color: "#b388ff" }
Text {
anchors.centerIn: parent
text: bar.clock
                    horizontalAlignment: Text.AlignHCenter
                    lineHeight: 0.9
color: "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
MouseArea {
    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
    onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/windose-calendar"])
}
}
// Кнопка EXIT.EXE [×]
            Rectangle {
                width: 28; height: 26
                color: setMa.containsMouse ? "#008ca8" : "#132c3d"
                border.color: "#4a2a75"; border.width: 2
                Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#7b52ab" }
                Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#7b52ab" }
                Text {
                    anchors.centerIn: parent
                    text: "⚙"
                    color: "#f5ecff"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
                }
                MouseArea {
                    id: setMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    
                    onClicked: Quickshell.execDetached(["setsid", "-f", "qs", "-p", bar.home + "/.local/share/windose-settings/shell.qml"])
                }
            }

Rectangle {
width: 28; height: 26
color: pwrMa.containsMouse ? "#ff3b8d" : "#ff74c6"
border.color: "#4a2a75"; border.width: 2
Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#59244f" }
Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#59244f" }
Text {
anchors.centerIn: parent
text: "×"
color: "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 14 }
}
MouseArea {
id: pwrMa
anchors.fill: parent
hoverEnabled: true
cursorShape: Qt.PointingHandCursor

onClicked: Quickshell.execDetached(["qs", "-p", bar.powerQml])
}
}
}
}
}
