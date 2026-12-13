import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-clicker"
    exclusionMode: ExclusionMode.Ignore
    mask: Region { item: gameCard }
    id: game
    visible: true
    implicitWidth: 360
    implicitHeight: 350
    color: "transparent"

    property real subs: 0
    property int perClick: 1
    property int perSec: 0
    property int costMic: 25
    property int costRing: 100
    property int costGpu: 450
    property real popScale: 1.0
    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"

    readonly property bool isLight: theme === "light"
    readonly property color bg: isLight ? "#fff5fc" : "#180b2b"
    readonly property color card: isLight ? "#ffe8f6" : "#24133d"
    readonly property color hdr: isLight ? "#ff74c6" : "#4d2f7a"
    readonly property color acc: isLight ? "#ff3ea5" : "#ff74c6"
    readonly property color acc2: isLight ? "#8a4fff" : "#72ecff"
    readonly property color txt: isLight ? "#2b1252" : "#f5ecff"

    Process {
        id: loadProc
        command: ["sh", "-c", "printf '%s|%s\n' \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)\" \"$(cat ~/.config/overdose-clicker.state 2>/dev/null || echo '0|1|0|25|100|450')\""]
        stdout: StdioCollector {
            onStreamFinished: {
                let a = text.trim().split("|")
                if (a.length >= 7) {
                    game.theme = a[0] || "dark"
                    game.subs = parseFloat(a[1]) || 0
                    game.perClick = parseInt(a[2]) || 1
                    game.perSec = parseInt(a[3]) || 0
                    game.costMic = parseInt(a[4]) || 25
                    game.costRing = parseInt(a[5]) || 100
                    game.costGpu = parseInt(a[6]) || 450
                }
            }
        }
    }

    Process {
        id: langPoll
        command: ["sh", "-c", "cat ~/.config/windose-lang 2>/dev/null || echo ru"]
        stdout: StdioCollector { onStreamFinished: { let l = text.trim(); if (l) game.lang = l } }
    }
    Timer { interval: 800; running: true; repeat: true; triggeredOnStart: true; onTriggered: { if (!langPoll.running) langPoll.running = true } }

    function saveState() {
        Quickshell.execDetached(["sh", "-c",
            "printf '%s|%s|%s|%s|%s|%s\\n' " + Math.floor(game.subs) + " " + game.perClick + " " + game.perSec + " " + game.costMic + " " + game.costRing + " " + game.costGpu + " > ~/.config/overdose-clicker.state"
        ])
    }

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            if (game.perSec > 0) {
                game.subs += game.perSec
                game.saveState()
            }
        }
    }

    SequentialAnimation {
        id: clickPop
        NumberAnimation { target: game; property: "popScale"; to: 0.94; duration: 45 }
        NumberAnimation { target: game; property: "popScale"; to: 1.0; duration: 85 }
    }

    Component.onCompleted: loadProc.running = true

    Rectangle {
        id: gameCard
        x: Math.max(40, (game.width - width) / 2)
        y: Math.max(40, (game.height - height) / 2)
        width: 360; height: 350
        color: game.bg; border.color: game.acc; border.width: 2
        Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#ffffff"; opacity: 0.65 }
        Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#ffffff"; opacity: 0.65 }

        // Шапка окна
        Rectangle {
            x: 4; y: 4; width: parent.width - 8; height: 24; color: game.hdr
            Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: game.isEn ? "🎮 CLICKER.EXE // STREAM CLICKER" : "🎮 OVERDOSE // CLICKER.EXE"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            Rectangle {
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                width: 16; height: 16; color: "#ff5c8a"
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { game.saveState(); Qt.quit() } }
            }
        }

        // Счётчик фолловеров
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 38 }
            spacing: 2
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "♡ " + Math.floor(game.subs) + (game.isEn ? " FOLLOWERS" : " ФОЛЛОВЕРОВ"); color: game.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 18 } }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "+" + game.perClick + (game.isEn ? " / click   •   +" : " / клик   •   +") + game.perSec + (game.isEn ? " / sec" : " / сек"); color: game.acc2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
        }

        // Главная кнопка стрима
        Rectangle {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 96 }
            width: 250; height: 56; scale: game.popScale
            color: game.acc; border.color: "#ffffff"; border.width: 2
            Text { anchors.centerIn: parent; text: game.isEn ? "📹 GO LIVE! ♡" : "📹 ПРОВЕСТИ СТРИМ! ♡"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 } }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { clickPop.restart(); game.subs += game.perClick; game.saveState() }
            }
        }

        // 3 апгрейда
        Column {
            anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 168; leftMargin: 14; rightMargin: 14 }
            spacing: 8

            Rectangle {
                width: parent.width; height: 48; color: game.card; border.color: game.subs >= game.costMic ? game.acc : "#4d2f7a"; border.width: 1
                Text { x: 10; y: 7; text: game.isEn ? "🎤 Studio Microphone (+1/click)" : "🎤 Студийный микрофон (+1/клик)"; color: game.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Text { x: 10; y: 25; text: (game.isEn ? "Price: " : "Цена: ") + game.costMic + " ♡"; color: game.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                MouseArea { anchors.fill: parent; enabled: game.subs >= game.costMic; cursorShape: Qt.PointingHandCursor; onClicked: { game.subs -= game.costMic; game.perClick += 1; game.costMic = Math.floor(game.costMic * 1.6); game.saveState() } }
            }

            Rectangle {
                width: parent.width; height: 48; color: game.card; border.color: game.subs >= game.costRing ? game.acc2 : "#4d2f7a"; border.width: 1
                Text { x: 10; y: 7; text: game.isEn ? "💡 Ring Light (+3/sec auto)" : "💡 Кольцевая лампа (+3/сек авто)"; color: game.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Text { x: 10; y: 25; text: (game.isEn ? "Price: " : "Цена: ") + game.costRing + " ♡"; color: game.acc2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                MouseArea { anchors.fill: parent; enabled: game.subs >= game.costRing; cursorShape: Qt.PointingHandCursor; onClicked: { game.subs -= game.costRing; game.perSec += 3; game.costRing = Math.floor(game.costRing * 1.7); game.saveState() } }
            }

            Rectangle {
                width: parent.width; height: 48; color: game.card; border.color: game.subs >= game.costGpu ? game.acc : "#4d2f7a"; border.width: 1
                Text { x: 10; y: 7; text: game.isEn ? "⚡ RX 570 Overclock 60FPS (+12/sec auto)" : "⚡ Разгон RX 570 60FPS (+12/сек авто)"; color: game.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Text { x: 10; y: 25; text: (game.isEn ? "Price: " : "Цена: ") + game.costGpu + " ♡"; color: game.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                MouseArea { anchors.fill: parent; enabled: game.subs >= game.costGpu; cursorShape: Qt.PointingHandCursor; onClicked: { game.subs -= game.costGpu; game.perSec += 12; game.costGpu = Math.floor(game.costGpu * 1.8); game.saveState() } }
            }
        }
    }
}
