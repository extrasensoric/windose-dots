import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: pet
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-pet"
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region { item: card }

    readonly property string home: Quickshell.env("HOME") || ""
    property int love: 70
    property int stress: 20
    property int sugar: 55
    property string theme: "dark"

    property bool isSpeaking: false
    property string queuedMood: ""
    property string queuedMsg: ""

    readonly property bool isLight: theme === "light"
    readonly property color bg: isLight ? "#f8f0ff" : "#24163b"
    readonly property color hdr: isLight ? "#ff74c6" : "#4d2f7a"
    readonly property color brd: isLight ? "#d62976" : "#ff74c6"
    readonly property color txt: isLight ? "#2b1252" : "#f5ecff"
    readonly property color trk: isLight ? "#e8d7f5" : "#180e29"

    Process {
        id: loadProc
        command: ["sh", "-c", "printf '%s|%s\n' \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)\" \"$(cat ~/.config/overdose-pet.state 2>/dev/null || echo '70|20|55')\""]
        stdout: StdioCollector {
            onStreamFinished: {
                let p = text.trim().split("|")
                if (p.length >= 4) {
                    pet.theme = p[0] || "dark"
                    pet.love = parseInt(p[1]) || 70
                    pet.stress = parseInt(p[2]) || 20
                    pet.sugar = parseInt(p[3]) || 55
                }
            }
        }
    }

    function clamp(v) { return Math.max(0, Math.min(100, v)) }

    function dispatchSpeech(mood, msg) {
        pet.isSpeaking = true
        let stamp = Date.now()
        Quickshell.execDetached(["sh", "-c",
            "printf '%s:%s:%s\\n' '" + stamp + "' '" + mood + "' \"$1\" > /tmp/windose-jine",
            "sh", msg
        ])
        // Длительность печати (42мс * длина) + 500мс пауза после окончания сообщения
        speechLockTimer.interval = Math.max(900, msg.length * 42 + 500)
        speechLockTimer.restart()
    }

    Timer {
        id: speechLockTimer
        repeat: false
        onTriggered: {
            pet.isSpeaking = false
            if (pet.queuedMsg !== "") {
                let m = pet.queuedMood
                let t = pet.queuedMsg
                pet.queuedMood = ""
                pet.queuedMsg = ""
                pet.dispatchSpeech(m, t)
            }
        }
    }

    function interact(mode) {
        let mood = "CALM"
        let msg = ""
        if (mode === "pet") {
            pet.love = clamp(pet.love + 8)
            pet.stress = clamp(pet.stress - 12)
            let lines = ["мурр~ так намного спокойнее!", "хехе, ещё погладь меня ♡", "стресс сразу ушёл~ спасибо!"]
            msg = lines[Math.floor(Math.random() * lines.length)]
        } else if (mode === "sweet") {
            pet.sugar = clamp(pet.sugar + 18)
            pet.stress = clamp(pet.stress - 5)
            pet.love = clamp(pet.love + 4)
            let lines = ["омномном! вкуснятина~ 🍰", "сладкое спасает мир! ✨", "ещё кусочек тортика? ♡"]
            msg = lines[Math.floor(Math.random() * lines.length)]
        } else if (mode === "stream") {
            pet.love = clamp(pet.love + 14)
            pet.stress = clamp(pet.stress + 18)
            pet.sugar = clamp(pet.sugar - 12)
            if (pet.stress >= 80) {
                mood = "TSUN"
                msg = "хватит стримов, у меня перегруз! (＞﹏＜)"
            } else {
                let lines = ["† ПРЯМОЙ ЭФИР ПОШЁЛ †", "чат в восторге от нашего сетапа! 💖", "донаты сыпятся, погнали~"]
                msg = lines[Math.floor(Math.random() * lines.length)]
            }
        } else if (mode === "chill") {
            pet.stress = clamp(pet.stress - 22)
            pet.sugar = clamp(pet.sugar - 5)
msg = "отдыхаем под лоу-фай и звёзды... ☾"
}
Quickshell.execDetached(["sh", "-c", "printf '%s|%s|%s\n' " + pet.love + " " + pet.stress + " " + pet.sugar + " > ~/.config/overdose-pet.state"])
if (pet.isSpeaking) {
// Если фраза ещё идёт — запоминаем последнюю реакцию и скажем её через 0.5с после окончания текущей
pet.queuedMood = mood
pet.queuedMsg = msg
} else {
pet.dispatchSpeech(mood, msg)
}
}
Component.onCompleted: loadProc.running = true
Rectangle {
id: card
x: Math.max(20, pet.width - 310)
y: Math.max(40, pet.height - 390)
width: 280; height: 178
color: pet.bg; border.color: pet.brd; border.width: 2
Rectangle {
x: 2; y: 2; width: parent.width - 4; height: 22; color: pet.hdr
Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: "🎀 KANGEL // ТАМАГОЧИ"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
MouseArea {
anchors { fill: parent; rightMargin: 24 }
cursorShape: Qt.SizeAllCursor
property real sx: 0; property real sy: 0
onPressed: (mouse) => { sx = mouse.x; sy = mouse.y }
onPositionChanged: (mouse) => {
card.x = Math.max(0, Math.min(pet.width - card.width, card.x + mouse.x - sx))
card.y = Math.max(0, Math.min(pet.height - card.height, card.y + mouse.y - sy))
}
}
Rectangle {
anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
width: 16; height: 16; color: "#ff5c8a"; border.color: "#36124d"; border.width: 1
Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
}
}
Column {
x: 10; y: 30; width: parent.width - 20; spacing: 6
Row {
spacing: 6
Text { width: 64; text: "♡ ЛЮБОВЬ"; color: "#ff74c6"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
Row { spacing: 2; Repeater { model: 15; Rectangle { width: 9; height: 6; color: (index * 6.6) < pet.love ? "#ff74c6" : pet.trk } } }
Text { text: pet.love + "%"; color: pet.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
}
Row {
spacing: 6
Text { width: 64; text: "⚡ СТРЕСС"; color: "#ff5c8a"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
Row { spacing: 2; Repeater { model: 15; Rectangle { width: 9; height: 6; color: (index * 6.6) < pet.stress ? "#ff5c8a" : pet.trk } } }
Text { text: pet.stress + "%"; color: pet.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
}
Row {
spacing: 6
Text { width: 64; text: "🍰 САХАР"; color: "#72ecff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
Row { spacing: 2; Repeater { model: 15; Rectangle { width: 9; height: 6; color: (index * 6.6) < pet.sugar ? "#72ecff" : pet.trk } } }
Text { text: pet.sugar + "%"; color: pet.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
}
}
Grid {
x: 10; y: 86; columns: 2; spacing: 6
Rectangle { width: 127; height: 36; color: pet.trk; border.color: "#ff74c6"; border.width: 1; Text { anchors.centerIn: parent; text: "♡ Погладить"; color: pet.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.interact("pet") } }
Rectangle { width: 127; height: 36; color: pet.trk; border.color: "#72ecff"; border.width: 1; Text { anchors.centerIn: parent; text: "🍰 Вкусняшка"; color: pet.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.interact("sweet") } }
Rectangle { width: 127; height: 36; color: "#ff74c6"; border.color: "#ffffff"; border.width: 1; Text { anchors.centerIn: parent; text: "📹 Стрим!"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.interact("stream") } }
Rectangle { width: 127; height: 36; color: pet.trk; border.color: pet.brd; border.width: 1; Text { anchors.centerIn: parent; text: "☾ Отдых"; color: pet.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.interact("chill") } }
}
}
}
