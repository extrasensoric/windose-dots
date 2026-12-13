import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string hoverSfx: home + "/.local/share/ocr-overlay/hover.wav"
    readonly property string crackSfx: home + "/.local/share/ocr-overlay/crack.wav"
    readonly property string voiceSfx: home + "/.local/share/ocr-overlay/voice.wav"

    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"
    property int hoveredIdx: -1
    property int pickedIdx: -1
    property string stage: "PICK" // PICK | EXEC
    property bool showCracks: false
    property var pendingCmd: []

    property string userLine: ""
    property string kangelLine: ""
    property bool showUserMsg: false
    property bool showKangelMsg: false
    property int typedCount: 0
    property real progressVal: 0.0

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color wBg:     isLight ? "#fff5fc" : (isDusk ? "#24123b" : "#180b2b")
    readonly property color wCard:   isLight ? "#ffe8f6" : (isDusk ? "#321a52" : "#22103d")
    readonly property color wHeader: isLight ? "#ff74c6" : (isDusk ? "#6b329c" : "#3d186e")
    readonly property color wAccent: isLight ? "#ff3ea5" : (isDusk ? "#ff94c8" : "#ff74c6")
    readonly property color wCyan:   isLight ? "#8a4fff" : (isDusk ? "#ffc478" : "#72ecff")
    readonly property color wText:   isLight ? "#36124d" : "#fff0f8"
    readonly property color wSub:    isLight ? "#7a4499" : "#b896d4"

    readonly property var actions: [
        {
            k: "1", icon: "🔒", t: "LOCK", sub: "Блокировка", spr: "calm.png",
            hoverMsg: "отойдёшь на минутку? я покараулю экран~",
            uMsg: "Отойду ненадолго, присмотри тут!",
            kMsg: "хорошо-хорошо, никого не подпущу~ ♡",
            cmd: [win.home + "/.local/bin/windose-lock"]
        },
        {
            k: "2", icon: "🌙", t: "SLEEP", sub: "Спящий режим", spr: "night.png",
            hoverMsg: "глазки слипаются? давай уложу систему~",
            uMsg: "Пора немного подремать, уходим в сон.",
            kMsg: "спокойных снов~ я буду ждать пробуждения!",
            cmd: ["systemctl", "suspend"]
        },
        {
            k: "3", icon: "🚪", t: "LOGOUT", sub: "Выйти из сессии", spr: "calm.png",
            hoverMsg: "хочешь перезайти в профиль?",
            uMsg: "Выйду из сессии на секунду.",
            kMsg: "только не задерживайся, ладно? (＞﹏＜)",
            cmd: ["hyprctl", "dispatch", "exit"]
        },
        {
            k: "4", icon: "🔄", t: "REBOOT", sub: "Перезагрузка", spr: "tsun.png",
            hoverMsg: "перетряхнём систему и освежим память?",
            uMsg: "Сейчас всё сделаю и сразу вернусь!",
            kMsg: "давай быстрее, я уже скучаю по стриму~!",
            cmd: ["systemctl", "reboot"]
        },
        {
            k: "5", icon: "⏻", t: "POWER OFF", sub: "Выключить ПК", spr: "tsun.png",
            hoverMsg: "уже выключаешь меня?.. ну вот...",
            uMsg: "На сегодня всё, выключаю компьютер.",
            kMsg: "ну ладно... отдохни как следует, пока-пока~ ♡",
            cmd: ["systemctl", "poweroff"]
        }
    ]

    readonly property string activeSprite: {
        if (pickedIdx >= 0) return actions[pickedIdx].spr
        if (hoveredIdx >= 0) return actions[hoveredIdx].spr
        return "calm.png"
    }

    readonly property string activeTopMsg: {
        if (pickedIdx >= 0) return actions[pickedIdx].hoverMsg
        if (hoveredIdx >= 0) return actions[hoveredIdx].hoverMsg
        return win.isEn ? "where are you going?.. pick an action~" : "куда собираешься?.. выбери действие~"
    }

    function choose(idx) {
        if (stage !== "PICK") return
        unhoverTimer.stop()
        pickedIdx = idx
        pendingCmd = actions[idx].cmd
        userLine = actions[idx].uMsg
        kangelLine = actions[idx].kMsg
        typedCount = 0
        progressVal = 0.0
        showUserMsg = true
        showKangelMsg = false
        stage = "EXEC"
        showCracks = true
        Quickshell.execDetached(["pw-play", crackSfx])
        replyDelayTimer.restart()
    }

    Timer {
        id: unhoverTimer
        interval: 260; repeat: false
        onTriggered: { if (win.stage === "PICK") win.hoveredIdx = -1 }
    }

    Timer {
        id: replyDelayTimer
        interval: 650; repeat: false
        onTriggered: {
            win.showKangelMsg = true
            typeTimer.restart()
            progAnim.start()
        }
    }

    Timer {
        id: typeTimer
        interval: 34; repeat: true
        onTriggered: {
            if (win.typedCount >= win.kangelLine.length) {
                stop()
                execDelay.restart()
                return
            }
            const ch = win.kangelLine[win.typedCount]
            win.typedCount += 1
            if (ch !== " " && win.typedCount % 2 === 1) {
                Quickshell.execDetached(["pw-play", win.voiceSfx])
            }
        }
    }

    NumberAnimation {
        id: progAnim
        target: win; property: "progressVal"
        from: 0.0; to: 1.0; duration: 1550
        easing.type: Easing.InOutQuad
    }

    Timer {
        id: execDelay
        interval: 550
        onTriggered: {
            Quickshell.execDetached(win.pendingCmd)
            Qt.quit()
        }
    }

    Process {
        id: themeProc
        command: ["sh", "-c", "printf "%s|%s" "$(cat ~/.config/windose-theme 2>/dev/null || echo dark)" "$($HOME/.local/bin/windose-lang get)""]
        stdout: StdioCollector { onStreamFinished: let sp = text.trim().split("|"); win.theme = sp[0] || "dark"; if (sp[1]) win.lang = sp[1] }
    }

    Component.onCompleted: { themeProc.running = true; focusScope.forceActiveFocus() }

    FocusScope {
        id: focusScope
        anchors.fill: parent
        Keys.onEscapePressed: if (win.stage === "PICK") Qt.quit()
        Keys.onPressed: (ev) => {
            if (win.stage !== "PICK") return
            if (ev.key === Qt.Key_1) win.choose(0)
            else if (ev.key === Qt.Key_2) win.choose(1)
            else if (ev.key === Qt.Key_3) win.choose(2)
            else if (ev.key === Qt.Key_4) win.choose(3)
            else if (ev.key === Qt.Key_5) win.choose(4)
        }
    }

    Rectangle { anchors.fill: parent; color: "#120624"; opacity: 0.68 }
    MouseArea {
        anchors.fill: parent
        onClicked: { if (win.stage === "PICK") Qt.quit() }
    }

    // Общий центрированный контейнер: EXIT.EXE слева + мини-чатик JINE справа при выборе
    Row {
        id: containerRow
        anchors.centerIn: parent
        spacing: 12

        // 1. Главное окно EXIT.EXE
        Item {
            width: 500; height: 278

            Rectangle { x: 6; y: 6; width: parent.width; height: parent.height; color: "#090214"; opacity: 0.9 }
            Rectangle {
                anchors.fill: parent
                color: win.wBg; border.color: win.wAccent; border.width: 2

                Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#ffffff"; opacity: 0.65 }
                Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#ffffff"; opacity: 0.65 }

                Rectangle {
                    x: 4; y: 4; width: parent.width - 8; height: 26
                    color: win.stage === "EXEC" ? "#b8256b" : win.wHeader
                    Text {
                        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                        text: win.stage === "EXEC" ? "⚠ SHUTDOWN.SYS // ПРОЩАНИЕ..." : "⏻ EXIT.EXE // Питание over // DOSE"
                        color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                    Rectangle {
                        visible: win.stage === "PICK"
                        anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                        width: 48; height: 18; color: win.wBg; border.color: "#36124d"; border.width: 1
                        Text { anchors.centerIn: parent; text: "[ESC]"; color: win.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                    }
                }

                // Блок портрета и подсказки при наведении
                Rectangle {
                    x: 12; y: 38; width: parent.width - 24; height: 92
                    color: win.wCard; border.color: win.wHeader; border.width: 2

                    Rectangle {
                        x: 8; y: 8; width: 76; height: 76
                        color: win.wBg; border.color: win.wCyan; border.width: 2; clip: true
                        Image {
                            x: 2
                            y: 2 + ((typeTimer.running && win.typedCount % 2 === 1) ? -3 : 0)
                            width: parent.width - 4; height: parent.height - 4
                            fillMode: Image.PreserveAspectCrop; smooth: true
                            source: "file://" + win.home + "/.local/share/windose-jine/" + win.activeSprite
                        }
                    }

                    Column {
                        x: 96; y: 10; width: parent.width - 108; spacing: 5
                        Row {
                            spacing: 6
                            Text { text: "🎀 KAngel:"; color: win.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: win.stage === "EXEC" ? "[в чате справа →]" : "[ожидание выбора]"; color: win.wCyan; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Text {
width: parent.width; wrapMode: Text.WordWrap
text: "«" + win.activeTopMsg + "»"
color: win.wText; lineHeight: 1.25
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
}
}
}
// 5 кнопок действий
Grid {
x: 12; y: 140; columns: 3; spacing: 8
Repeater {
model: win.actions
delegate: Item {
readonly property bool hov: (win.stage === "PICK") && ma.containsMouse
readonly property bool chosen: (win.stage === "EXEC") && (win.pickedIdx === index)
readonly property bool broken: (win.stage === "EXEC") && win.showCracks && (win.pickedIdx !== index)
width: 153; height: 54
Rectangle {
x: broken ? (index % 2 === 0 ? -2 : 2) : 0
y: hov ? -2 : (broken ? 3 : 0)
width: parent.width; height: parent.height
color: chosen ? win.wAccent : (hov ? win.wHeader : win.wCard)
border.color: chosen ? "#ffffff" : (hov ? win.wAccent : (broken ? "#593b78" : win.wCyan))
border.width: (hov || chosen) ? 2 : 1
opacity: broken ? 0.45 : 1.0
Behavior on y { NumberAnimation { duration: 100 } }
Row {
anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } spacing: 7
Text { text: modelData.icon; color: chosen ? "#140824" : (hov ? "#ffffff" : win.wAccent); font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 } }
Column {
spacing: 1
Text { text: "[" + modelData.k + "] " + modelData.t; color: chosen ? "#140824" : (hov ? "#ffffff" : win.wText); font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
Text { text: modelData.sub; color: chosen ? "#2c0d45" : (hov ? "#ffe8f6" : win.wSub); font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
}
Canvas {
visible: broken
anchors.fill: parent
onVisibleChanged: if (visible) requestPaint()
onPaint: {
const c = getContext("2d")
c.clearRect(0, 0, width, height)
const segs = [[12,0],[16,8],[22,18],[18,30],[24,44],[110,0],[102,12],[112,24],[104,38]]
for (let i = 0; i < segs.length; i++) {
c.fillStyle = "#090214"; c.fillRect(segs[i][0], segs[i][1], 3, 3)
c.fillStyle = "#ff5c8a"; c.fillRect(segs[i][0] + 2, segs[i][1] + 2, 2, 2)
}
}
}
MouseArea {
id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onEntered: {
if (win.stage === "PICK") {
unhoverTimer.stop()
win.hoveredIdx = index
Quickshell.execDetached(["pw-play", win.hoverSfx])
}
}
onExited: { if (win.hoveredIdx === index) unhoverTimer.restart() }
onClicked: win.choose(index)
}
}
}
}
}
// Прогресс-бар
Rectangle {
x: 12; y: parent.height - 20; width: parent.width - 24; height: 10
color: win.wCard; border.color: win.wHeader; border.width: 1
Rectangle {
x: 1; y: 1; height: parent.height - 2
width: win.stage === "EXEC" ? Math.max(0, (parent.width - 2) * win.progressVal) : 0
color: win.wAccent
}
}
}
}
// 2. Выезжающий мини-чатик JINE справа при выборе действия
Item {
visible: win.stage === "EXEC"
width: win.stage === "EXEC" ? 320 : 0
height: 278
Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
Rectangle { x: 6; y: 6; width: parent.width; height: parent.height; color: "#090214"; opacity: 0.9 }
Rectangle {
anchors.fill: parent
color: win.wBg; border.color: win.wCyan; border.width: 2
Rectangle {
x: 2; y: 2; width: parent.width - 4; height: 26
color: win.wHeader
Text {
anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
text: win.isEn ? "💬 JINE.EXE // Chat with KAngel" : "💬 JINE.EXE // Чат с KAngel"
color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
}
}
Column {
x: 12; y: 38; width: parent.width - 24; spacing: 12
// Сообщение пользователя (справа)
Rectangle {
visible: win.showUserMsg
anchors.right: parent.right
width: parent.width - 24
height: uTxt.implicitHeight + 34
color: win.wHeader; border.color: win.wCyan; border.width: 1
Column {
anchors { fill: parent; margins: 8 } spacing: 3
Text { text: win.isEn ? "👤 You (ayanami):" : "👤 Ты (ayanami):"; color: win.wCyan; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
Text {
id: uTxt; width: parent.width; wrapMode: Text.WordWrap
text: win.userLine; color: "#ffffff"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
}
}
}
// Ответ KAngel (слева, печатается по буквам)
Rectangle {
visible: win.showKangelMsg
anchors.left: parent.left
width: parent.width - 12
height: kTxt.implicitHeight + 24
color: win.wCard; border.color: win.wAccent; border.width: 2
Column {
anchors { fill: parent; margins: 8 } spacing: 4
Text { text: "🎀 KAngel:"; color: win.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
Text {
id: kTxt; width: parent.width - 16; wrapMode: Text.WordWrap
text: win.kangelLine.slice(0, win.typedCount)
color: win.wText
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
}
}
}
}
}
}
}
