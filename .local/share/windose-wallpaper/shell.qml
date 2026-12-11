import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: bg
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Background

    property string theme: "light"
    readonly property bool isNight: theme === "dark"
    property real tick: 0

    Process {
        id: themePoll
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo light"]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim()
                if (t && t !== bg.theme) bg.theme = t
            }
        }
    }

    Timer {
        interval: 350; running: true; repeat: true; triggeredOnStart: true
        onTriggered: { if (!themePoll.running) themePoll.running = true }
    }

    // Плавный тик анимации (60 FPS)
    Timer {
        interval: 16; running: true; repeat: true
        onTriggered: bg.tick += 0.35
    }

    // Небо с плавным переходом цветов
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: bg.isNight ? "#0e061c" : "#a8e4ff"
                Behavior on color { ColorAnimation { duration: 500 } }
            }
            GradientStop {
                position: 0.48
                color: bg.isNight ? "#201238" : "#e0d4fc"
                Behavior on color { ColorAnimation { duration: 500 } }
            }
            GradientStop {
                position: 0.84
                color: bg.isNight ? "#3a1a4e" : "#fcd2ee"
                Behavior on color { ColorAnimation { duration: 500 } }
            }
            GradientStop {
                position: 1.0
                color: bg.isNight ? "#522260" : "#ffe4f6"
                Behavior on color { ColorAnimation { duration: 500 } }
            }
        }
    }

    // Ретро-сетка WINDOSE
    Canvas {
        anchors.fill: parent
        opacity: bg.isNight ? 0.14 : 0.10
        onPaint: {
            const c = getContext("2d")
            c.clearRect(0, 0, width, height)
            c.strokeStyle = "#b388ff"
            c.lineWidth = 1
            for (let x = 0; x < width; x += 64) {
                c.beginPath(); c.moveTo(x, 0); c.lineTo(x, height); c.stroke()
            }
            for (let y = 0; y < height; y += 64) {
                c.beginPath(); c.moveTo(0, y); c.lineTo(width, y); c.stroke()
            }
        }
    }

    // Ночной полумесяц
    Item {
        visible: opacity > 0.01
        opacity: bg.isNight ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 500 } }
        x: bg.width - 460; y: 120; width: 220; height: 220

        Rectangle {
            anchors.centerIn: parent
            width: 220; height: 220; radius: 110
            color: "#ff74c6"
            opacity: 0.16 + Math.sin(bg.tick * 0.03) * 0.06
        }
        Rectangle {
            anchors.centerIn: parent
            width: 170; height: 170; radius: 85
            color: "#fff0fc"
        }
        Rectangle {
            x: 68; y: 4
            width: 164; height: 164; radius: 82
            color: "#150a28"
        }
    }

    // Мерцающие звёзды и блики
    Repeater {
        model: 34
        delegate: Item {
            readonly property real rx: ((index * 197 + 43) % 100) / 100.0
            readonly property real ry: ((index * 131 + 19) % 85) / 100.0
            readonly property bool isCross: index % 4 === 0
            x: bg.width * rx
            y: bg.height * ry
            width: 14; height: 14
            opacity: 0.35 + 0.6 * Math.abs(Math.sin(bg.tick * 0.04 + index))

            Rectangle {
                visible: !isCross
                anchors.centerIn: parent
                width: (index % 3) + 2; height: width; radius: width / 2
                color: index % 2 === 0 ? "#ffffff" : "#72ecff"
            }
            Item {
                visible: isCross
                anchors.fill: parent
                Rectangle { anchors.centerIn: parent; width: 12; height: 2; color: bg.isNight ? "#ff74c6" : "#ffffff" }
                Rectangle { anchors.centerIn: parent; width: 2; height: 12; color: bg.isNight ? "#ff74c6" : "#ffffff" }
            }
        }
    }

    // Падающая звезда в ночном режиме
    Item {
        id: meteor
        visible: bg.isNight
        width: 140; height: 3
        rotation: 24
        opacity: 0

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.7; color: "#72ecff" }
                GradientStop { position: 1.0; color: "#ffffff" }
            }
        }

        SequentialAnimation {
            running: bg.isNight
            loops: Animation.Infinite
            PauseAnimation { duration: 4000 }
            ScriptAction {
                script: {
                    meteor.x = bg.width * (0.2 + Math.random() * 0.5)
                    meteor.y = bg.height * (0.05 + Math.random() * 0.25)
                }
            }
            ParallelAnimation {
                NumberAnimation { target: meteor; property: "x"; to: meteor.x + 420; duration: 650; easing.type: Easing.OutQuad }
                NumberAnimation { target: meteor; property: "y"; to: meteor.y + 190; duration: 650; easing.type: Easing.OutQuad }
                SequentialAnimation {
                    NumberAnimation { target: meteor; property: "opacity"; to: 0.95; duration: 150 }
                    NumberAnimation { target: meteor; property: "opacity"; to: 0.0; duration: 500 }
                }
            }
        }
    }

    // 5 плавно плывущих облаков (в обеих темах!)
    Repeater {
        model: 5
        delegate: Item {
            readonly property real sc: index === 0 ? 1.25 : (index === 1 ? 0.85 : (index === 2 ? 1.4 : (index === 3 ? 1.1 : 1.2)))
            readonly property real spd: index === 0 ? 0.7 : (index === 1 ? 0.5 : (index === 2 ? 0.85 : (index === 3 ? 0.6 : 0.75)))
            readonly property real startOff: index * 540
            y: index === 0 ? 180 : (index === 1 ? 110 : (index === 2 ? 250 : (index === 3 ? 730 : 800)))
            width: 300 * sc
            height: 120 * sc
            x: ((bg.tick * spd + startOff) % (bg.width + width + 100)) - width

            // Тень
            Item {
                y: 12 * sc; anchors.fill: parent
                opacity: 0.9
                Rectangle { x: 20 * sc; y: 35 * sc; width: 240 * sc; height: 60 * sc; radius: 30 * sc; color: bg.isNight ? "#160b2a" : "#d0baf0" }
                Rectangle { x: 55 * sc; y: 10 * sc; width: 110 * sc; height: 80 * sc; radius: 40 * sc; color: bg.isNight ? "#160b2a" : "#d0baf0" }
                Rectangle { x: 125 * sc; y: 18 * sc; width: 100 * sc; height: 75 * sc; radius: 38 * sc; color: bg.isNight ? "#160b2a" : "#d0baf0" }
            }
            // Тело
            Item {
                anchors.fill: parent
                Rectangle { x: 20 * sc; y: 35 * sc; width: 240 * sc; height: 60 * sc; radius: 30 * sc; color: bg.isNight ? "#301a52" : "#fffcff" }
                Rectangle { x: 55 * sc; y: 10 * sc; width: 110 * sc; height: 80 * sc; radius: 40 * sc; color: bg.isNight ? "#301a52" : "#fffcff" }
                Rectangle { x: 125 * sc; y: 18 * sc; width: 100 * sc; height: 75 * sc; radius: 38 * sc; color: bg.isNight ? "#301a52" : "#fffcff" }
            }
        }
    }
}
