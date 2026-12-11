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

    readonly property string home: Quickshell.env("HOME")
    property string theme: "dark"
    property string wallStyle: "grid"
    property string customPath: ""
    property int rev: 1
    property real phase: 0

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    // 3 отдельные цветовые гаммы для одних и тех же обоев
    readonly property color cTop: isLight ? "#ffe3f4" : (isDusk ? "#2b1347" : "#120722")
    readonly property color cBot: isLight ? "#ffc2e5" : (isDusk ? "#7a2c6e" : "#2b124c")
    readonly property color cGrid: isLight ? "#22ff69b4" : (isDusk ? "#33ff9ad5" : "#28b87aff")
    readonly property color cAccent: isLight ? "#ff5eb5" : (isDusk ? "#ff94c8" : "#f498cc")
    readonly property color cAccent2: isLight ? "#a86bff" : (isDusk ? "#ffc478" : "#9d5cff")

    Process {
        id: stateProc
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark; echo '---'; [ -f ~/.config/windose-wall-style ] && cat ~/.config/windose-wall-style || echo grid; echo '---'; [ -f ~/.config/windose-wall-custom ] && cat ~/.config/windose-wall-custom || echo ''"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: (raw) => {
                let p = raw.split("---\n")
                if (p.length >= 3) {
                    root.theme = p[0].trim()
                    root.wallStyle = p[1].trim() || "grid"
                    let cp = p[2].trim()
                    if (cp !== root.customPath) { root.customPath = cp; root.rev += 1 }
                }
            }
        }
    }

    Timer { interval: 700; running: true; repeat: true; onTriggered: stateProc.running = true }
    NumberAnimation on phase { from: 0; to: 1; duration: 12000; loops: Animation.Infinite; running: true }
    Component.onCompleted: stateProc.running = true

    // Пользовательская картинка (если выбрана через "Свои обои...")
    Image {
        anchors.fill: parent
        visible: root.customPath !== ""
        fillMode: Image.PreserveAspectCrop
        source: root.customPath !== "" ? ("file://" + root.customPath + "?r=" + root.rev) : ""
    }

    // ЖИВЫЕ ОБОИ OVER // DOSE
    Item {
        anchors.fill: parent
        visible: root.customPath === ""

        // Градиент неба
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.cTop }
                GradientStop { position: 1.0; color: root.cBot }
            }
        }

        // Движущаяся пиксельная сетка на фоне
        Canvas {
            id: gridCanvas
            anchors.fill: parent
            property real shift: (root.phase * 48) % 48
            onShiftChanged: requestPaint()
            onPaint: {
                let ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.cGrid
                ctx.lineWidth = 1
                let step = 48
                for (let x = shift - step; x < width; x += step) {
                    ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke()
                }
                for (let y = shift - step; y < height; y += step) {
                    ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke()
                }
            }
        }
// 6. MATRIX — цифровой дождь символов over // DOSE
        Repeater {
            model: root.wallStyle === "matrix" ? 30 : 0
            Column {
                property real speed: 1.0 + (index % 5) * 0.3
                property real localT: (root.phase * speed + index * 0.17) % 1.0
                x: 24 + index * 64
                y: -260 + localT * (root.height + 520)
                spacing: 6
                Repeater {
                    model: 6
                    Text {
                        text: ["♡", "0", "1", "★", "X", "A"][(index + modelData) % 6]
                        color: modelData === 5 ? root.cAccent : root.cAccent2
                        opacity: 0.25 + modelData * 0.14
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
                    }
                }
            }
        }
    }
}
