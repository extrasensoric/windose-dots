import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: mascot
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top

    // Пропускаем клики сквозь весь экран, кроме самой фигурки KAngel и её облачка!
    mask: Region {
        item: hitArea
    }

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"
    property bool isAngry: false
    property string bubbleText: ""
    property real bobY: 0
    property real sparkTick: 0
    property string lastStamp: ""
    property bool dragging: false

    readonly property bool isLight: theme === "light"
    readonly property color bgBox: isLight ? "#f8f0ff" : (theme === "dusk" ? "#1b1f3b" : "#24163b")
    readonly property color borderCol: theme === "dusk" ? "#d88c9a" : "#ff74c6"
    readonly property color textCol: isLight ? "#2b1252" : (theme === "dusk" ? "#f2d0a9" : "#f5ecff")

    SequentialAnimation on bobY {
        running: !mascot.dragging; loops: Animation.Infinite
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
        id: returnTimer
        interval: 1000
        onTriggered: {
            if (mascot.dragging) return
            mascot.bubbleText = "но я хочу обратно! (＞﹏＜)"
            Quickshell.execDetached([mascot.home + "/.local/bin/windose-sfx", "ws"])
            spriteWrap.x = mascot.width - spriteWrap.width - 16
            spriteWrap.y = mascot.height - spriteWrap.height - 34
            hideTimer.restart()
        }
    }

    Timer {
        id: hideTimer
        interval: 6500
        onTriggered: {
            mascot.bubbleText = ""
            mascot.isAngry = false
        }
    }

    // Кликабельная и перетаскиваемая область (сама фигурка + облачко)
    Item {
        id: hitArea
        x: spriteWrap.x - (mascot.bubbleText !== "" ? 280 : 0)
        y: spriteWrap.y
        width: spriteWrap.width + (mascot.bubbleText !== "" ? 280 : 0)
        height: spriteWrap.height
    }

    // Диалоговое облачко (автоматически перекидывается вправо, если утащить KAngel к левому краю)
    Rectangle {
        visible: mascot.bubbleText !== ""
        x: spriteWrap.x > 300 ? (spriteWrap.x - width - 8) : (spriteWrap.x + spriteWrap.width + 8)
        y: spriteWrap.y + 44
        width: Math.min(268, msgTxt.implicitWidth + 36)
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

    // Перетаскиваемая фигурка KAngel
    Item {
        id: spriteWrap
        width: kangelSprite.implicitWidth || 160
        height: kangelSprite.implicitHeight || 225
        x: mascot.width - width - 16
        y: mascot.height - height - 34
        Behavior on x { enabled: !mascot.dragging; NumberAnimation { duration: 650; easing.type: Easing.OutBack } }
        Behavior on y { enabled: !mascot.dragging; NumberAnimation { duration: 650; easing.type: Easing.OutBack } }
        transform: Translate { y: mascot.dragging ? 0 : mascot.bobY }
        rotation: mascot.dragging ? -6 : 0
        Behavior on rotation { NumberAnimation { duration: 150 } }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width, 150)
            height: Math.min(parent.height, 150)
            radius: width / 2
            color: mascot.isAngry ? "#ff3b8d" : "#ff74c6"
            opacity: mascot.dragging ? 0.28 : (0.14 + 0.06 * Math.sin(mascot.sparkTick * 0.8))
        }

        Image {
            id: kangelSprite
            anchors.fill: parent
            smooth: true
            mipmap: true
            source: "file://" + mascot.home + "/.local/share/windose-mascot/" + (mascot.isAngry ? "chibi-tsun.png" : "chibi-idle.png")
        }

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
            id: dragMa
            anchors.fill: parent
            cursorShape: mascot.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real startX: 0
            property real startY: 0
            property bool moved: false

            onPressed: mouse => {
                startX = mouse.x
                startY = mouse.y
                moved = false
                mascot.dragging = true
                returnTimer.stop()
            }
            onPositionChanged: mouse => {
                if (!pressed) return
                const dx = mouse.x - startX
                const dy = mouse.y - startY
                if (Math.abs(dx) > 4 || Math.abs(dy) > 4) moved = true
                spriteWrap.x = Math.max(0, Math.min(mascot.width - spriteWrap.width, spriteWrap.x + dx))
                spriteWrap.y = Math.max(0, Math.min(mascot.height - spriteWrap.height - 30, spriteWrap.y + dy))
            }
            onReleased: {
                mascot.dragging = false
                if (!moved) {
                    Quickshell.execDetached([mascot.home + "/.local/bin/windose-say", "idle"])
                } else {
                    mascot.bubbleText = "уиии~ полетели! (≧▽≦)"
                    returnTimer.restart()
                    hideTimer.restart()
                }
            }
        }
    }
}
