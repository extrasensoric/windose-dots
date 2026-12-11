import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: mascot
    anchors { bottom: true; right: true }
    margins { bottom: 32; right: 12 }
    implicitWidth: 380
    implicitHeight: 136
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"
    property string sprite: "calm.png"
    property string bubbleText: ""
    property real bobY: 0
    property string lastStamp: ""

    readonly property bool isLight: theme === "light"
    readonly property color bgBox: isLight ? "#f8f0ff" : (theme === "dusk" ? "#1b1f3b" : "#24163b")
    readonly property color borderCol: theme === "dusk" ? "#d88c9a" : "#ff74c6"
    readonly property color textCol: isLight ? "#2b1252" : (theme === "dusk" ? "#f2d0a9" : "#f5ecff")

    // Плавное покачивание KAngel
    SequentialAnimation on bobY {
        running: true; loops: Animation.Infinite
        NumberAnimation { to: -4; duration: 1400; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: 1400; easing.type: Easing.InOutSine }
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
                        mascot.sprite = (mood === "tsun" || mood === "angry") ? "tsun.png" : (mascot.theme === "dark" ? "night.png" : "calm.png")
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
            mascot.sprite = mascot.theme === "dark" ? "night.png" : "calm.png"
        }
    }

    // Диалоговое облачко слева от KAngel
    Rectangle {
        visible: mascot.bubbleText !== ""
        anchors { right: avatarBox.left; rightMargin: 10; bottom: parent.bottom; bottomMargin: 16 }
        width: Math.min(256, msgTxt.implicitWidth + 36)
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

    // Сама KAngel в правом нижнем углу
    Item {
        id: avatarBox
        width: 104; height: 112
        anchors { right: parent.right; bottom: parent.bottom }
        y: mascot.bobY

        // Пиксельная рамка-подложка
        Rectangle {
            anchors { fill: parent; topMargin: 8 }
            color: mascot.bgBox
            border.color: mascot.borderCol
            border.width: 2
            clip: true

            Image {
                anchors.fill: parent
                anchors.margins: 2
                fillMode: Image.PreserveAspectCrop
                source: "file://" + mascot.home + "/.local/share/windose-jine/" + (mascot.bubbleText === "" ? (mascot.theme === "dark" ? "night.png" : "calm.png") : mascot.sprite)
            }
        }

        // Бейдж имени сверху
        Rectangle {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top }
            width: 72; height: 16
            color: mascot.borderCol
            Text {
                anchors.centerIn: parent
                text: "K-ANGEL"
                color: "#140824"
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached([mascot.home + "/.local/bin/windose-say", "idle"])
        }
    }
}
