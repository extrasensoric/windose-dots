import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "windose-widgets"
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region { item: widgetsCol }

    property string theme: "dark"
    property bool showWidgets: true
    property string timeStr: "21:45"
    property string secStr: "00"
    property string dateStr: "ПТ • 11 ДЕК"
    property string moodTxt: "STREAMING ♡"

    property int cpuPct: 0
    property string cpuTemp: "40°"
    property int gpuPct: 0
    property string gpuTemp: "45°"
    property string ramTxt: "4.2/16ГБ"
    property int ramPct: 25
    property string vramTxt: "1.1/8ГБ"
    property int vramPct: 14
    property string netDl: "0 КБ/с"
    property string netUl: "0 КБ/с"

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color wBg:      isLight ? "#f7fff5fc" : (isDusk ? "#f023103b" : "#f0160929")
    readonly property color wHeader:  isLight ? "#ff77c2"   : (isDusk ? "#6b329c"   : "#3a1869")
    readonly property color wBorder:  isLight ? "#4d1d66"   : (isDusk ? "#ff94c8"   : "#f498cc")
    readonly property color wAccent:  isLight ? "#ff3ea5"   : (isDusk ? "#ff94c8"   : "#f498cc")
    readonly property color wAccent2: isLight ? "#8a4fff"   : (isDusk ? "#ffc478"   : "#9d6bff")
    readonly property color wTrack:   isLight ? "#ffd6ef"   : (isDusk ? "#3a1d5c"   : "#261242")
    readonly property color wText:    isLight ? "#36124d"   : "#fff0f8"
    readonly property color wSub:     isLight ? "#7a4499"   : "#b896d4"

    Process {
        id: sysProc
        command: [Quickshell.env("HOME") + "/.local/bin/windose-sysmon-data"]
        stdout: SplitParser {
            onRead: (line) => {
                let p = line.trim().split("|")
                if (p.length >= 11) {
                    root.theme = p[0]
                    root.cpuPct = parseInt(p[1]) || 0
                    root.cpuTemp = p[2]
                    root.gpuPct = parseInt(p[3]) || 0
                    root.gpuTemp = p[4]
                    root.ramTxt = p[5]
                    root.ramPct = parseInt(p[6]) || 0
                    root.vramTxt = p[7]
                    root.vramPct = parseInt(p[8]) || 0
                    root.netDl = p[9]
                    root.netUl = p[10]
                    root.moodTxt = (root.cpuPct > 75 || root.gpuPct > 80) ? "OVERDOSE ⚡" : "CHILL STREAM ♡"
                }
            }
        }
    }

    Process {
        id: cfgProc
        command: ["sh", "-c", "[ -f ~/.config/windose-hide-widgets ] && echo 0 || echo 1"]
        stdout: SplitParser { onRead: (d) => root.showWidgets = (d.trim() === "1") }
    }

    function updateClock() {
        let now = new Date()
        root.timeStr = String(now.getHours()).padStart(2, "0") + ":" + String(now.getMinutes()).padStart(2, "0")
        root.secStr = String(now.getSeconds()).padStart(2, "0")
        let days = ["ВС", "ПН", "ВТ", "СР", "ЧТ", "ПТ", "СБ"]
        let months = ["ЯНВ", "ФЕВ", "МАР", "АПР", "МАЙ", "ИЮН", "ИЮЛ", "АВГ", "СЕН", "ОКТ", "НОЯ", "ДЕК"]
        root.dateStr = days[now.getDay()] + " • " + now.getDate() + " " + months[now.getMonth()]
    }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: { root.updateClock(); if (new Date().getSeconds() % 2 === 0) { sysProc.running = true; cfgProc.running = true } } }
    Component.onCompleted: { sysProc.running = true; cfgProc.running = true; root.updateClock() }

    Column {
        id: widgetsCol
        visible: root.showWidgets
        anchors { top: parent.top; left: parent.left; topMargin: 24; leftMargin: 24 }
        spacing: 16

        Rectangle {
            width: 326; height: 132
            color: root.wBg; border.color: root.wBorder; border.width: 2

            // Минималистичная шапка окна
            Rectangle {
                x: 2; y: 2; width: parent.width - 4; height: 22; color: root.wHeader
                Text {
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    text: "▦ clock.exe"
                    color: "#ffffff"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                }
            }

            // Крупные монолитные пиксельные цифры по центру (как на референсе)
            Text {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 34 }
                text: root.timeStr
                color: root.wText
                font { family: "OverdosePixel"; pixelSize: 52; letterSpacing: 2 }
            }

            // Строка даты с сердечком снизу без лишних рамок
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 }
                spacing: 6
                Text { text: "♡"; color: root.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 } }
                Text {
                    text: {
                        let d = new Date()
                        let days = ["воскресенье", "понедельник", "вторник", "среда", "четверг", "пятница", "суббота"]
                        let months = ["января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"]
                        return days[d.getDay()] + ", " + d.getDate() + " " + months[d.getMonth()] + " ·"
                    }
                    color: root.wSub
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
            }
        }

        Rectangle {
            width: 326; height: 254
            color: root.wBg; border.color: root.wBorder; border.width: 2
            Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#ffffff"; opacity: 0.65 }
            Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#ffffff"; opacity: 0.65 }
            Rectangle {
                x: 4; y: 4; width: parent.width - 8; height: 22; color: root.wHeader
                Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: "⚡ VITALS.EXE // SYSTEM"; color: "#ffffff"; font { family: "Press Start 2P"; pixelSize: 8 } }
                Text { anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: "60FPS"; color: "#ffffff"; font { family: "Press Start 2P"; pixelSize: 7 } }
            }
            Column {
                anchors { fill: parent; topMargin: 36; leftMargin: 14; rightMargin: 14; bottomMargin: 10 }
                spacing: 12
                Column {
                    width: parent.width; spacing: 5
                    Item { width: parent.width; height: 12
                        Text { text: "♥ CPU LOAD"; color: root.wAccent; font { family: "Press Start 2P"; pixelSize: 8 } }
                        Text { anchors.right: parent.right; text: root.cpuPct + "% " + root.cpuTemp; color: root.wText; font { family: "Press Start 2P"; pixelSize: 8 } }
                    }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 8; color: (index * 6.25) < root.cpuPct ? root.wAccent : root.wTrack } } }
                }
                Column {
                    width: parent.width; spacing: 5
                    Item { width: parent.width; height: 12
                        Text { text: "✦ GPU CORE"; color: root.wAccent2; font { family: "Press Start 2P"; pixelSize: 8 } }
                        Text { anchors.right: parent.right; text: root.gpuPct + "% " + root.gpuTemp; color: root.wText; font { family: "Press Start 2P"; pixelSize: 8 } }
                    }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 8; color: (index * 6.25) < root.gpuPct ? root.wAccent2 : root.wTrack } } }
                }
                Column {
                    width: parent.width; spacing: 5
                    Item { width: parent.width; height: 12
                        Text { text: "◈ RAM POOL"; color: root.wSub; font { family: "Press Start 2P"; pixelSize: 8 } }
                        Text { anchors.right: parent.right; text: root.ramTxt; color: root.wText; font { family: "Press Start 2P"; pixelSize: 8 } }
                    }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 8; color: (index * 6.25) < root.ramPct ? root.wAccent : root.wTrack } } }
                }
                Column {
                    width: parent.width; spacing: 5
                    Item { width: parent.width; height: 12
                        Text { text: "❖ GPU VRAM"; color: root.wSub; font { family: "Press Start 2P"; pixelSize: 8 } }
                        Text { anchors.right: parent.right; text: root.vramTxt; color: root.wText; font { family: "Press Start 2P"; pixelSize: 8 } }
                    }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 8; color: (index * 6.25) < root.vramPct ? root.wAccent2 : root.wTrack } } }
                }
                Rectangle {
                    width: parent.width; height: 24; color: root.wTrack; border.color: root.wBorder; border.width: 1
                    Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: "NET ↓" + root.netDl; color: root.wAccent; font { family: "Press Start 2P"; pixelSize: 7 } }
                    Text { anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: "↑" + root.netUl; color: root.wAccent2; font { family: "Press Start 2P"; pixelSize: 7 } }
                }
            }
        }
    }
}
