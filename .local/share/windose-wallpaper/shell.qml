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
    color: cSkyTop

    property string theme: "dark"
    property string wallStyle: "grid"
    property string customPath: ""
    property int rev: 1
    property real phase: 0

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color cSkyTop:   isLight ? "#bce6ff" : (isDusk ? "#261242" : "#0e061c")
    readonly property color cSkyMid:   isLight ? "#ffd9f0" : (isDusk ? "#6e2968" : "#220e3d")
    readonly property color cSkyBot:   isLight ? "#fff2fa" : (isDusk ? "#d96b96" : "#3b1763")
    readonly property color cOrb:      isLight ? "#ffffff" : (isDusk ? "#ffbe85" : "#f7a8d8")
    readonly property color cCityFar:  isLight ? "#d8c4f2" : (isDusk ? "#3a1954" : "#190b2e")
    readonly property color cCityNear: isLight ? "#b799e0" : (isDusk ? "#210d36" : "#10061f")
    readonly property color cWinLit:   isLight ? "#ff5eb5" : (isDusk ? "#ffd180" : "#f498cc")
    readonly property color cCloud:    isLight ? "#ffffff" : (isDusk ? "#b85c94" : "#4a247a")
    readonly property color cAccent2:  isLight ? "#934dff" : (isDusk ? "#ff94c8" : "#a366ff")

    Process {
        id: stateProc
        command: ["sh", "-c", "printf '%s|%s|%s\n' \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)\" \"$(cat ~/.config/windose-wall-style 2>/dev/null || echo grid)\" \"$(cat ~/.config/windose-wall-custom 2>/dev/null || echo '')\""]
        stdout: SplitParser {
            onRead: (line) => {
                let p = line.trim().split("|")
                if (p.length >= 2) {
                    root.theme = p[0] || "dark"
                    root.wallStyle = p[1] || "grid"
                    let cp = p[2] || ""
                    if (cp !== root.customPath) { root.customPath = cp; root.rev += 1 }
                }
            }
        }
    }

    Timer { interval: 500; running: true; repeat: true; onTriggered: stateProc.running = true }
    NumberAnimation on phase { from: 0; to: 1; duration: 22000; loops: Animation.Infinite; running: true }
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

        // Базовый градиент неба под выбранную тему
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.cSkyTop }
                GradientStop { position: 0.58; color: root.cSkyMid }
                GradientStop { position: 1.0; color: root.cSkyBot }
            }
        }

        // СЦЕНА 1: TOKYO SKYLINE (выбирается карточкой "☾ Ame Night Grid" или "🌅 Dusk Horizon")
        Item {
            anchors.fill: parent
            visible: root.wallStyle === "grid" || root.wallStyle === "synth"

            Repeater {
                model: root.isLight ? 0 : 45
                Rectangle {
                    property real t: (root.phase * 4.0 + index * 0.17) % 1.0
                    x: (index * 211) % Math.max(200, root.width)
                    y: (index * 97) % Math.max(150, root.height * 0.58)
                    width: (index % 3 === 0) ? 4 : 2; height: width
                    color: index % 4 === 0 ? root.cWinLit : "#ffffff"
                    opacity: 0.25 + 0.75 * Math.abs(Math.sin(t * 3.1415))
                }
            }

            Item {
                x: root.width * 0.72; y: root.height * 0.18
                Rectangle { anchors.centerIn: parent; width: 220; height: 220; radius: 110; color: root.cOrb; opacity: 0.08 }
                Rectangle { anchors.centerIn: parent; width: 156; height: 156; radius: 78; color: root.cOrb; opacity: 0.16 }
                Rectangle { anchors.centerIn: parent; width: 104; height: 104; radius: 52; color: root.cOrb; opacity: 0.92 }
            }

            Repeater {
                model: 7
                Item {
                    property real spd: 0.35 + (index % 3) * 0.18
                    x: ((root.phase * spd + index * 0.14) % 1.0) * (root.width + 360) - 260
                    y: 90 + (index * 63) % 260
                    opacity: root.isLight ? 0.88 : 0.42
                    Rectangle { x: 20; y: 18; width: 170; height: 24; color: root.cCloud }
                    Rectangle { x: 42; y: 4; width: 115; height: 18; color: root.cCloud }
                    Rectangle { x: 68; y: -8; width: 64; height: 14; color: root.cCloud }
                }
            }

            Row {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 36 }
                spacing: 2
                Repeater { model: 34; Rectangle { width: 58; height: 110 + ((index * 47) % 130); anchors.bottom: parent.bottom; color: root.cCityFar } }
            }

            Row {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 36 }
                spacing: 4
                Repeater {
                    model: 24
                    Rectangle {
                        id: bld; property int bIdx: index
                        width: 82; height: 75 + ((index * 61) % 125); anchors.bottom: parent.bottom; color: root.cCityNear
                        Grid {
                            anchors { top: parent.top; topMargin: 12; horizontalCenter: parent.horizontalCenter }
                            columns: 3; spacing: 8
                            Repeater {
                                model: 9
                                Rectangle {
                                    width: 8; height: 10; visible: ((bld.bIdx * 7 + index * 3) % 5) !== 0
                                    color: ((bld.bIdx + index) % 4 === 0) ? root.cWinLit : root.cCityFar
                                    opacity: ((bld.bIdx + index) % 4 === 0) ? (0.65 + 0.35 * Math.sin(root.phase * 12 + index)) : 0.45
                                }
                            }
                        }
                    }
                }
            }
        }

        // СЦЕНА 2: HEARTS — плывущие пиксельные сердечки ("♡ KAngel Hearts")
        Repeater {
            model: root.wallStyle === "hearts" ? 32 : 0
            Text {
                property real localT: (root.phase * (1.4 + (index % 5) * 0.35) + index * 0.13) % 1.0
                x: ((index * 179) % Math.max(200, root.width - 60)) + Math.sin(localT * 6.28 + index) * 32
                y: root.height * (1.05 - localT * 1.15)
                text: index % 3 === 0 ? "♡" : "♥"
                color: index % 2 === 0 ? root.cWinLit : root.cAccent2
                opacity: 0.85
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 22 + (index % 4) * 8 }
            }
        }

        // СЦЕНА 3: CLOUDS — пастельные пиксельные облака и звёздочки ("☁ Angel Cloud")
        Repeater {
            model: root.wallStyle === "clouds" ? 14 : 0
            Item {
                property real localT: (root.phase * (0.8 + (index % 4) * 0.25) + index * 0.19) % 1.0
                x: -240 + localT * (root.width + 480)
                y: 80 + ((index * 137) % Math.max(200, root.height - 260))
                opacity: 0.85
                Rectangle { x: 20; y: 18; width: 170; height: 26; color: root.cCloud }
                Rectangle { x: 44; y: 4; width: 112; height: 18; color: root.cCloud }
                Rectangle { x: 70; y: -8; width: 60; height: 14; color: root.cOrb }
            }
        }

        // СЦЕНА 4: PULSE — неоновые окна WINDOSE ("💖 Overdose Neon")
        Repeater {
            model: root.wallStyle === "pulse" ? 5 : 0
            Rectangle {
                property real localT: (root.phase * 4.0 + index * 0.2) % 1.0
                anchors.centerIn: parent
                width: 140 + localT * 1200; height: 90 + localT * 700
                color: "transparent"; border.color: index % 2 === 0 ? root.cWinLit : root.cAccent2; border.width: 3
                opacity: (1.0 - localT) * 0.85
            }
        }

        // СЦЕНА 5: MATRIX — цифровой дождь символов ("⚡ Cyber Stream")
        Repeater {
            model: root.wallStyle === "matrix" ? 30 : 0
            Column {
                property real localT: (root.phase * (2.2 + (index % 5) * 0.5) + index * 0.17) % 1.0
                x: 24 + index * 64; y: -260 + localT * (root.height + 520); spacing: 6
                Repeater {
                    model: 6
                    Text {
                        text: ["♡", "0", "1", "★", "X", "A"][(index + modelData) % 6]
                        color: modelData === 5 ? root.cWinLit : root.cAccent2
                        opacity: 0.4 + modelData * 0.12
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 14 }
                    }
                }
            }
        }

        // CRT-сканлайны поверх любой сцены
        Canvas {
            anchors.fill: parent
            opacity: root.isLight ? 0.04 : 0.08
            onPaint: {
                let ctx = getContext("2d")
                ctx.fillStyle = "#000000"
                for (let y = 0; y < height; y += 4) ctx.fillRect(0, y, width, 1)
            }
        }
    }
}
