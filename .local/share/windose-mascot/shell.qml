import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: mascot
    anchors { bottom: true; right: true }
    margins { bottom: 28; right: 14 }
    implicitWidth: 440
    implicitHeight: 186
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"
    property bool isAngry: false
    property string bubbleText: ""
    property real bobY: 0
    property string lastStamp: ""

    readonly property bool isLight: theme === "light"
    readonly property color bgBox: isLight ? "#f8f0ff" : (theme === "dusk" ? "#1b1f3b" : "#24163b")
    readonly property color borderCol: theme === "dusk" ? "#d88c9a" : "#ff74c6"
    readonly property color textCol: isLight ? "#2b1252" : (theme === "dusk" ? "#f2d0a9" : "#f5ecff")

    // Живое дыхание / покачивание KAngel
    SequentialAnimation on bobY {
        running: true; loops: Animation.Infinite
        NumberAnimation { to: -5; duration: 1300; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: 1300; easing.type: Easing.InOutSine }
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

    // Диалоговое облачко слева от фигурки KAngel
    Rectangle {
        visible: mascot.bubbleText !== ""
        anchors { right: kangelSprite.left; rightMargin: 4; bottom: parent.bottom; bottomMargin: 36 }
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

    // Прозрачный чиби-арт KAngel в полный рост прямо поверх обоев и бара
    Image {
        id: kangelSprite
        width: 160; height: 180
        anchors { right: parent.right; bottom: parent.bottom }
        transform: Translate { y: mascot.bobY }
        smooth: false
        source: "file://" + mascot.home + "/.local/share/windose-mascot/" + (mascot.isAngry ? "chibi-tsun.png" : "chibi-idle.png")

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached([mascot.home + "/.local/bin/windose-say", "idle"])
        }
    }
}
