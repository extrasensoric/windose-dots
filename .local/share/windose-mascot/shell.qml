import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: mascot
    anchors { bottom: true; right: true }
    margins { bottom: 28; right: 12 }
    implicitWidth: 480
    implicitHeight: 270
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"
    property bool isAngry: false
    property string bubbleText: ""
    property real bobY: 0
    property real sparkTick: 0
    property string lastStamp: ""

    readonly property bool isLight: theme === "light"
    readonly property color bgBox: isLight ? "#f8f0ff" : (theme === "dusk" ? "#1b1f3b" : "#24163b")
    readonly property color borderCol: theme === "dusk" ? "#d88c9a" : "#ff74c6"
    readonly property color textCol: isLight ? "#2b1252" : (theme === "dusk" ? "#f2d0a9" : "#f5ecff")

    // Плавное дыхание / левитация
    SequentialAnimation on bobY {
        running: true; loops: Animation.Infinite
        NumberAnimation { to: -6; duration: 1450; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: 1450; easing.type: Easing.InOutSine }
    }

    Timer {
        interval: 30; running: true; repeat: true
        onTriggered: mascot.sparkTick += 0.08
    }

    Process {
        id: pollState
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark; echo '---'; [ -f /tmp/windose-jine-msg ] && cat /tmp/windose-jine-msg || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("---")
                const t = (parts[0] || "dark").trim()
                if (t) mascot.theme = t

                const raw = (parts[1] || "").trim()
                if (raw && raw !== mascot.lastStamp) {
                    const first = (mascot.lastStamp === "")
                    mascot.lastStamp = raw
                    if (!first) {
                        const cols = raw.split("|")
                        const mood = (cols[1] || "CALM").toLowerCase()
                        mascot.isAngry = (mood === "tsun" || mood === "angry")
                        mascot.bubbleText = cols.slice(2).join("|") || cols[0]
                        hideTimer.restart()
                    }
                }
            }
        }
    }

    Timer {
        interval: 400; running: true; repeat: true; triggeredOnStart: true
        onTriggered: { if (!pollState.running) pollState.running = true }
    }

    Timer {
        id: hideTimer
        interval: 6500
        onTriggered: {
            mascot.bubbleText = ""
            mascot.isAngry = false
        }
    }

    // Диалоговое облачко слева от KAngel
    Rectangle {
        visible: mascot.bubbleText !== ""
        anchors { right: spriteWrap.left; rightMargin: 8; bottom: parent.bottom; bottomMargin: 6; bottomMargin: 42 }
        width: Math.min(270, msgTxt.implicitWidth + 36)
        height: Math.max(44, msgTxt.implicitHeight + 20)
        color: mascot.bgBox
        border.color: mascot.borderCol
        border.width: 2

        Text {
            id: msgTxt
            anchors { left: parent.left; leftMargin: 12; right: closeBtn.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
            wrapMode: Text.WordWrap
            text: mascot.bubbleText
            color: mascot.textCol
            font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
        }

        Text {
            id: closeBtn
            anchors { right: parent.right; rightMargin: 8; top: parent.top; topMargin: 6 }
            text: "×"
            color: mascot.borderCol
            font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
            MouseArea {
                anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor
                onClicked: mascot.bubbleText = ""
            }
        }
    }

    // Контейнер KAngel с мягким свечением и пиксельными блёстками
    Item {
        id: spriteWrap
        width: kangelSprite.implicitWidth
        height: kangelSprite.implicitHeight
        anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 6 }
        transform: Translate { y: mascot.bobY }

        // Мягкий пульсирующий неоновый ореол позади фигурки
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width, 150)
            height: Math.min(parent.height, 150)
            radius: width / 2
            color: mascot.isAngry ? "#ff3b8d" : "#ff74c6"
            opacity: 0.14 + 0.06 * Math.sin(mascot.sparkTick * 0.8)
        }

        // Сама картинка KAngel без фона
        Image {
            id: kangelSprite
            anchors.fill: parent
            smooth: true
            mipmap: true
            source: "file://" + mascot.home + "/.local/share/windose-mascot/" + (mascot.isAngry ? "chibi-tsun.png" : "chibi-idle.png")
        }

        // Мелкие мерцающие пиксельные звёздочки и сердечки вокруг
        Repeater {
            model: 5
            delegate: Item {
                readonly property real baseX: index === 0 ? 12 : (index === 1 ? spriteWrap.width - 18 : (index === 2 ? 22 : (index === 3 ? spriteWrap.width - 24 : spriteWrap.width * 0.5)))
                readonly property real baseY: index === 0 ? 28 : (index === 1 ? 36 : (index === 2 ? 110 : (index === 3 ? 124 : 12)))
                x: baseX + Math.sin(mascot.sparkTick + index * 1.4) * 4
                y: baseY + Math.cos(mascot.sparkTick * 0.9 + index) * 5
                opacity: 0.45 + 0.55 * Math.abs(Math.sin(mascot.sparkTick * 1.2 + index))

                Text {
                    text: index % 2 === 0 ? "✦" : "♡"
                    color: index % 2 === 0 ? "#72ecff" : "#ff74c6"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: index === 4 ? 13 : 11 }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached([mascot.home + "/.local/bin/windose-say", "idle"])
        }
    }
}
