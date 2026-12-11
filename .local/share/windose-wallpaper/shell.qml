import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "windose-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    color: cTop

    property string theme: "dark"
    property string wallStyle: "hearts"
    property string customPath: ""
    property int rev: 1
    property real phase: 0

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color cTop: isLight ? "#ffd9ef" : (isDusk ? "#2c124a" : "#130724")
    readonly property color cBot: isLight ? "#ffb3df" : (isDusk ? "#802b6e" : "#2d1150")
    readonly property color cGrid: isLight ? "#38ff5eb5" : (isDusk ? "#44ff9ad5" : "#33b87aff")
    readonly property color cAccent: isLight ? "#ff3ea5" : (isDusk ? "#ff8ec7" : "#f498cc")
    readonly property color cAccent2: isLight ? "#934dff" : (isDusk ? "#ffbe6b" : "#a366ff")

    Process {
        id: stateProc
        command: ["sh", "-c", "printf '%s|%s|%s\n' \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)\" \"$(cat ~/.config/windose-wall-style 2>/dev/null || echo hearts)\" \"$(cat ~/.config/windose-wall-custom 2>/dev/null || echo '')\""]
        stdout: SplitParser {
            onRead: (line) => {
                let p = line.trim().split("|")
                if (p.length >= 2) {
                    root.theme = p[0] || "dark"
                    root.wallStyle = p[1] || "hearts"
                    let cp = p[2] || ""
                    if (cp !== root.customPath) { root.customPath = cp; root.rev += 1 }
                }
            }
        }
    }

    Timer { interval: 600; running: true; repeat: true; onTriggered: stateProc.running = true }
    NumberAnimation on phase { from: 0; to: 1; duration: 10000; loops: Animation.Infinite; running: true }
    Component.onCompleted: stateProc.running = true

    Image {
        anchors.fill: parent
        visible: root.customPath !== ""
        fillMode: Image.PreserveAspectCrop
        source: root.customPath !== "" ? ("file://" + root.customPath + "?r=" + root.rev) : ""
    }

    Item {
        anchors.fill: parent
        visible: root.customPath === ""

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.cTop }
                GradientStop { position: 1.0; color: root.cBot }
            }
        }

        // Движущаяся пиксельная сетка
        Canvas {
            anchors.fill: parent
            property real shift: (root.phase * 48) % 48
            onShiftChanged: requestPaint()
            onPaint: {
                let ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.cGrid
                ctx.lineWidth = 1
                for (let x = shift - 48; x < width; x += 48) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke() }
                for (let y = shift - 48; y < height; y += 48) { ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke() }
            }
        }

        // 1. HEARTS — плывущие сердечки
        Repeater {
            model: root.wallStyle === "hearts" ? 30 : 0
            Text {
                property real localT: (root.phase * (0.7 + (index % 5) * 0.2) + index * 0.13) % 1.0
                x: ((index * 179) % Math.max(200, root.width - 60)) + Math.sin(localT * 6.28 + index) * 28
                y: root.height * (1.05 - localT * 1.15)
                text: index % 3 === 0 ? "♡" : "♥"
                color: index % 2 === 0 ? root.cAccent : root.cAccent2
                opacity: 0.85
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 22 + (index % 4) * 8 }
            }
        }

        // 2. CLOUDS — пиксельные облака
        Repeater {
            model: root.wallStyle === "clouds" ? 14 : 0
            Item {
                property real localT: (root.phase * (0.4 + (index % 4) * 0.15) + index * 0.19) % 1.0
                x: -220 + localT * (root.width + 440)
                y: 80 + ((index * 137) % Math.max(200, root.height - 260))
                opacity: 0.7
                Rectangle { width: 130; height: 30; color: root.cAccent }
                Rectangle { x: 22; y: -18; width: 82; height: 22; color: root.cAccent }
                Rectangle { x: 46; y: -28; width: 40; height: 14; color: root.cAccent2 }
            }
        }

        // 3. GRID — мерцающие звёзды
        Repeater {
            model: root.wallStyle === "grid" ? 40 : 0
            Text {
                property real localT: (root.phase * 1.5 + index * 0.21) % 1.0
                x: (index * 197) % Math.max(100, root.width)
                y: (index * 113) % Math.max(100, root.height)
                text: index % 2 === 0 ? "✦" : "★"
                color: index % 3 === 0 ? root.cAccent : root.cAccent2
                opacity: 0.3 + 0.7 * Math.abs(Math.sin(localT * 3.14))
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 16 + (index % 3) * 7 }
            }
        }

        // 4. PULSE — пульсирующие неоновые рамки
        Repeater {
            model: root.wallStyle === "pulse" ? 5 : 0
            Rectangle {
                property real localT: (root.phase * 2.0 + index * 0.2) % 1.0
                anchors.centerIn: parent
                width: 120 + localT * 1200; height: 80 + localT * 700
                color: "transparent"; border.color: index % 2 === 0 ? root.cAccent : root.cAccent2; border.width: 3
                opacity: (1.0 - localT) * 0.8
            }
        }

        // 5. SYNTH — синтвейв-солнце и горизонт
        Item {
            anchors.fill: parent; visible: root.wallStyle === "synth"
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.32; width: 320; height: 320; radius: 160; color: root.cAccent; opacity: 0.9 }
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: parent.height * 0.42; color: root.cTop; border.color: root.cAccent; border.width: 2
                Repeater {
                    model: 8
                    Rectangle {
                        property real localT: (root.phase * 3.0 + index / 8.0) % 1.0
                        width: parent.width; height: 2; y: Math.pow(localT, 1.7) * parent.height
                        color: root.cAccent; opacity: 0.35 + localT * 0.65
                    }
                }
            }
        }

        // 6. MATRIX — цифровой дождь символов
        Repeater {
            model: root.wallStyle === "matrix" ? 30 : 0
            Column {
                property real localT: (root.phase * (1.0 + (index % 5) * 0.25) + index * 0.17) % 1.0
                x: 24 + index * 64; y: -260 + localT * (root.height + 520); spacing: 6
                Repeater {
                    model: 6
                    Text {
                        text: ["♡", "0", "1", "★", "X", "A"][(index + modelData) % 6]
                        color: modelData === 5 ? root.cAccent : root.cAccent2
                        opacity: 0.35 + modelData * 0.13
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 14 }
                    }
                }
            }
        }
    }
}
