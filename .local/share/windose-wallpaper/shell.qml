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
    property string wallStyle: "city"
    property string customPath: ""
    property int rev: 1
    property real phase: 0

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    // Палитры под 3 темы (одна сцена — разная атмосфера)
    readonly property color cSkyTop:   isLight ? "#bce6ff" : (isDusk ? "#261242" : "#0e061c")
    readonly property color cSkyMid:   isLight ? "#ffd9f0" : (isDusk ? "#6e2968" : "#220e3d")
    readonly property color cSkyBot:   isLight ? "#fff2fa" : (isDusk ? "#d96b96" : "#3b1763")
    readonly property color cOrb:      isLight ? "#ffffff" : (isDusk ? "#ffbe85" : "#f7a8d8")
    readonly property color cCityFar:  isLight ? "#d8c4f2" : (isDusk ? "#3a1954" : "#190b2e")
    readonly property color cCityNear: isLight ? "#b799e0" : (isDusk ? "#210d36" : "#10061f")
    readonly property color cWinLit:   isLight ? "#ff69b4" : (isDusk ? "#ffd180" : "#f498cc")
    readonly property color cCloud:    isLight ? "#ffffff" : (isDusk ? "#b85c94" : "#4a247a")

    Process {
        id: stateProc
        command: ["sh", "-c", "printf '%s|%s|%s\n' \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)\" \"$(cat ~/.config/windose-wall-style 2>/dev/null || echo city)\" \"$(cat ~/.config/windose-wall-custom 2>/dev/null || echo '')\""]
        stdout: SplitParser {
            onRead: (line) => {
                let p = line.trim().split("|")
                if (p.length >= 2) {
                    root.theme = p[0] || "dark"
                    root.wallStyle = p[1] || "city"
                    let cp = p[2] || ""
                    if (cp !== root.customPath) { root.customPath = cp; root.rev += 1 }
                }
            }
        }
    }

    Timer { interval: 600; running: true; repeat: true; onTriggered: stateProc.running = true }
    NumberAnimation on phase { from: 0; to: 1; duration: 24000; loops: Animation.Infinite; running: true }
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

        // 1. Трёхступенчатый градиент неба
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.cSkyTop }
                GradientStop { position: 0.58; color: root.cSkyMid }
                GradientStop { position: 1.0; color: root.cSkyBot }
            }
        }

        // 2. Мерцающие звёзды (в ночной и закатной теме)
        Repeater {
            model: root.isLight ? 0 : 48
            Rectangle {
                property real t: (root.phase * 4.0 + index * 0.17) % 1.0
                x: (index * 211) % Math.max(200, root.width)
                y: (index * 97) % Math.max(150, root.height * 0.58)
                width: (index % 3 === 0) ? 4 : 2; height: width
                color: index % 4 === 0 ? root.cWinLit : "#ffffff"
                opacity: 0.25 + 0.75 * Math.abs(Math.sin(t * 3.1415))
            }
        }

        // 3. Падающие звёзды / метеоры
        Repeater {
            model: root.isLight ? 0 : 2
            Rectangle {
                property real mt: (root.phase * 3.0 + index * 0.5) % 1.0
                visible: mt < 0.22
                x: root.width * (0.25 + index * 0.45) + mt * 900
                y: 40 + mt * 420
                width: 48; height: 2; rotation: 25
                color: root.cWinLit
                opacity: (0.22 - mt) * 4.5
            }
        }

        // 4. Светило с многослойным мягким ореолом
        Item {
            x: root.width * 0.72; y: root.height * 0.18
            Rectangle { anchors.centerIn: parent; width: 220; height: 220; radius: 110; color: root.cOrb; opacity: 0.08 }
            Rectangle { anchors.centerIn: parent; width: 156; height: 156; radius: 78; color: root.cOrb; opacity: 0.16 }
            Rectangle { anchors.centerIn: parent; width: 104; height: 104; radius: 52; color: root.cOrb; opacity: 0.92 }
        }

        // 5. Многослойные пиксельные облака
        Repeater {
            model: 8
            Item {
                property real spd: 0.35 + (index % 3) * 0.18
                property real cx: ((root.phase * spd + index * 0.14) % 1.0) * (root.width + 360) - 260
                x: cx; y: 90 + (index * 63) % 280
                opacity: root.isLight ? 0.88 : 0.42
                Rectangle { x: 20; y: 18; width: 170; height: 24; color: root.cCloud }
                Rectangle { x: 42; y: 4; width: 115; height: 18; color: root.cCloud }
                Rectangle { x: 68; y: -8; width: 64; height: 14; color: root.cCloud }
                Rectangle { x: 0; y: 26; width: 210; height: 12; color: root.cCloud }
            }
        }

        // 6. Дальний силуэт ночного/дневного города
        Row {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 36 }
            spacing: 2
            Repeater {
                model: 34
                Rectangle {
                    width: 58; height: 110 + ((index * 47) % 130)
                    anchors.bottom: parent.bottom
                    color: root.cCityFar
                }
            }
        }

        // 7. Ближний силуэт крыш с мерцающими окнами
        Row {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 36 }
            spacing: 4
            Repeater {
                model: 24
                Rectangle {
                    id: bld
                    property int bIdx: index
                    width: 82; height: 75 + ((index * 61) % 125)
                    anchors.bottom: parent.bottom
                    color: root.cCityNear

                    // Антенна на крыше у каждого третьего здания
                    Rectangle {
                        visible: bIdx % 3 === 0
                        x: parent.width / 2; y: -22; width: 2; height: 22; color: root.cCityNear
                        Rectangle { x: -1; y: -3; width: 4; height: 4; color: root.cWinLit; opacity: 0.5 + 0.5 * Math.sin(root.phase * 25 + bIdx) }
                    }

                    // Сетка окошек
                    Grid {
                        anchors { top: parent.top; topMargin: 12; horizontalCenter: parent.horizontalCenter }
                        columns: 3; spacing: 8
                        Repeater {
                            model: 9
                            Rectangle {
                                width: 8; height: 10
                                visible: ((bld.bIdx * 7 + index * 3) % 5) !== 0
                                color: ((bld.bIdx + index) % 4 === 0) ? root.cWinLit : root.cCityFar
                                opacity: ((bld.bIdx + index) % 4 === 0) ? (0.65 + 0.35 * Math.sin(root.phase * 12 + index)) : 0.45
                            }
                        }
                    }
                }
            }
        }

        // 8. Тонкие CRT-сканлайны поверх фона для ретро-текстуры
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
