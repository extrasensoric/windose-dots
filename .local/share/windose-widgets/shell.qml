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
    property string timeStr: "22:10"
    property int cpuPct: 0; property string cpuTemp: "40°"
    property int gpuPct: 0; property string gpuTemp: "45°"
    property string ramTxt: "4.2/16ГБ"; property int ramPct: 25
    property string vramTxt: "1.1/8ГБ"; property int vramPct: 14
    property string netDl: "0 КБ/с"; property string netUl: "0 КБ/с"

    property string d1Txt: "0 / 0 ГБ"; property int d1Pct: 10
    property string d2Lbl: "HOME"; property string d2Txt: "0 / 0 ГБ"; property int d2Pct: 10

    property string mStat: "Stopped"
    property string mTitle: ""
    property string mArt: ""
    property int mPos: 0
    property string mArtFile: ""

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
        stdout: StdioCollector {
            onStreamFinished: {
                let p = text.trim().split("|")
                if (p.length >= 21) {
                    root.theme = p[0]
                    root.cpuPct = parseInt(p[1]) || 0; root.cpuTemp = p[2]
                    root.gpuPct = parseInt(p[3]) || 0; root.gpuTemp = p[4]
                    root.ramTxt = p[5]; root.ramPct = parseInt(p[6]) || 0
                    root.vramTxt = p[7]; root.vramPct = parseInt(p[8]) || 0
                    root.netDl = p[9]; root.netUl = p[10]
                    root.d1Txt = p[11]; root.d1Pct = parseInt(p[12]) || 0
                    root.d2Lbl = p[13]; root.d2Txt = p[14]; root.d2Pct = parseInt(p[15]) || 0
                    root.mStat = p[16]; root.mTitle = p[17]; root.mArt = p[18]
                    root.mPos = parseInt(p[19]) || 0; root.mArtFile = p[20]
                }
            }
        }
    }

    Process {
        id: cfgProc
        command: ["sh", "-c", "[ -f ~/.config/windose-hide-widgets ] && echo 0 || echo 1"]
        stdout: StdioCollector { onStreamFinished: root.showWidgets = (text.trim() === "1") }
    }

    function updateClock() {
        let now = new Date()
        root.timeStr = String(now.getHours()).padStart(2, "0") + ":" + String(now.getMinutes()).padStart(2, "0")
    }

    Timer { interval: 1500; running: true; repeat: true; onTriggered: { sysProc.running = true; cfgProc.running = true; root.updateClock() } }
    Component.onCompleted: { sysProc.running = true; cfgProc.running = true; root.updateClock() }

    Column {
        id: widgetsCol
        visible: root.showWidgets
        anchors { top: parent.top; left: parent.left; topMargin: 22; leftMargin: 24 }
        spacing: 12

        // 1. clock.exe
        Rectangle {
            width: 326; height: 124
            color: root.wBg; border.color: root.wBorder; border.width: 2
            Rectangle {
                x: 2; y: 2; width: parent.width - 4; height: 22; color: root.wHeader
                Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "▦ clock.exe"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            }
            Text {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 32 }
                text: root.timeStr; color: root.wText
                font { family: "OverdosePixel"; pixelSize: 50; letterSpacing: 2 }
            }
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 10 } spacing: 6
                Text { text: "♡"; color: root.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 } }
                Text {
                    text: {
                        let d = new Date()
                        let days = ["воскресенье", "понедельник", "вторник", "среда", "четверг", "пятница", "суббота"]
                        let months = ["января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"]
                        return days[d.getDay()] + ", " + d.getDate() + " " + months[d.getMonth()] + " ·"
                    }
                    color: root.wSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
            }
        }

        // 2. PLAYER.EXE (показывается автоматически, когда играет или на паузе трек)
        Rectangle {
            visible: root.mStat === "Playing" || root.mStat === "Paused"
            width: 326; height: 114
            color: root.wBg; border.color: root.wBorder; border.width: 2
            Rectangle {
                x: 2; y: 2; width: parent.width - 4; height: 22; color: root.wHeader
                Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "🎵 PLAYER.EXE // " + (root.mStat === "Playing" ? "LIVE" : "PAUSE"); color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            }
            Row {
                anchors { fill: parent; topMargin: 30; leftMargin: 10; rightMargin: 10; bottomMargin: 10 }
                spacing: 10
                Rectangle {
                    width: 68; height: 68; color: root.wTrack; border.color: root.wAccent; border.width: 1; clip: true
                    Text { anchors.centerIn: parent; text: "♪"; color: root.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 22 } visible: root.mArtFile === "" }
                    Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; source: root.mArtFile !== "" ? ("file://" + root.mArtFile) : ""; visible: root.mArtFile !== "" }
                }
                Column {
                    width: 224; spacing: 4
                    Text { width: parent.width; text: root.mTitle; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } elide: Text.ElideRight }
                    Text { width: parent.width; text: root.mArt; color: root.wSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } elide: Text.ElideRight }
                    Row {
                        spacing: 14
                        Text { text: "⏮"; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["playerctl", "previous"]) } }
                        Text { text: root.mStat === "Playing" ? "⏸" : "▶"; color: root.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["playerctl", "play-pause"]) } }
                        Text { text: "⏭"; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["playerctl", "next"]) } }
                    }
                    Row {
                        spacing: 2
                        Repeater {
                            model: 22
                            Rectangle { width: 8; height: 4; color: (index * 4.5) < root.mPos ? root.wAccent : root.wTrack }
                        }
                    }
                }
            }
        }
        // 3. VITALS.EXE
        Rectangle {
            width: 326; height: 234
            color: root.wBg; border.color: root.wBorder; border.width: 2
            Rectangle {
                x: 2; y: 2; width: parent.width - 4; height: 22; color: root.wHeader
                Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "⚡ VITALS.EXE // SYSTEM"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Text { anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } text: "60FPS"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
            }
            Column {
                anchors { fill: parent; topMargin: 32; leftMargin: 14; rightMargin: 14; bottomMargin: 10 }
                spacing: 10
                Column { width: parent.width; spacing: 4
                    Item { width: parent.width; height: 13; Text { text: "♥ CPU LOAD"; color: root.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } Text { anchors.right: parent.right; text: root.cpuPct + "%  " + root.cpuTemp; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 7; color: (index * 6.25) < root.cpuPct ? root.wAccent : root.wTrack } } }
                }
                Column { width: parent.width; spacing: 4
                    Item { width: parent.width; height: 13; Text { text: "✦ GPU CORE"; color: root.wAccent2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } Text { anchors.right: parent.right; text: root.gpuPct + "%  " + root.gpuTemp; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 7; color: (index * 6.25) < root.gpuPct ? root.wAccent2 : root.wTrack } } }
                }
                Column { width: parent.width; spacing: 4
                    Item { width: parent.width; height: 13; Text { text: "◈ RAM POOL"; color: root.wSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } Text { anchors.right: parent.right; text: root.ramTxt; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 7; color: (index * 6.25) < root.ramPct ? root.wAccent : root.wTrack } } }
                }
                Column { width: parent.width; spacing: 4
                    Item { width: parent.width; height: 13; Text { text: "❖ GPU VRAM"; color: root.wSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } Text { anchors.right: parent.right; text: root.vramTxt; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 7; color: (index * 6.25) < root.vramPct ? root.wAccent2 : root.wTrack } } }
                }
                Rectangle {
                    width: parent.width; height: 22; color: root.wTrack; border.color: root.wBorder; border.width: 1
                    Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: "NET  ↓ " + root.netDl; color: root.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
                    Text { anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: "↑ " + root.netUl; color: root.wAccent2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
                }
            }
        }

        // 4. STORAGE.EXE (Диски)
        Rectangle {
            width: 326; height: 118
            color: root.wBg; border.color: root.wBorder; border.width: 2
            Rectangle {
                x: 2; y: 2; width: parent.width - 4; height: 22; color: root.wHeader
                Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "💾 STORAGE.EXE // DISKS"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            }
            Column {
                anchors { fill: parent; topMargin: 32; leftMargin: 14; rightMargin: 14; bottomMargin: 10 }
                spacing: 10
                Column { width: parent.width; spacing: 4
                    Item { width: parent.width; height: 13; Text { text: "— Система (/)"; color: root.wSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } Text { anchors.right: parent.right; text: root.d1Txt; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 6; color: (index * 6.25) < root.d1Pct ? root.wAccent : root.wTrack } } }
                }
                Column { width: parent.width; spacing: 4
                    Item { width: parent.width; height: 13; Text { text: "— " + root.d2Lbl; color: root.wSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } Text { anchors.right: parent.right; text: root.d2Txt; color: root.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } }
                    Row { spacing: 4; Repeater { model: 16; Rectangle { width: 14; height: 6; color: (index * 6.25) < root.d2Pct ? root.wAccent2 : root.wTrack } } }
                }
            }
        }
    }
}
