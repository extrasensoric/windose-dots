import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

FloatingWindow {
    id: win
    title: "TASKMGR.EXE // over // DOSE 1.0"
    implicitWidth: 680
    implicitHeight: 460
    color: "transparent"

    property string theme: "dark"
    readonly property bool isLight: theme === "light"
    readonly property color bgMain: isLight ? "#fff5fc" : "#180b2b"
    readonly property color bgCard: isLight ? "#ffe8f6" : "#24123d"
    readonly property color headerBg: isLight ? "#ff88c8" : "#4a1e80"
    readonly property color accent: isLight ? "#ff5eb5" : "#f498cc"
    readonly property color borderCol: isLight ? "#4d1d66" : "#f498cc"
    readonly property color textMain: isLight ? "#36124d" : "#fff0f8"
    readonly property color textSub: isLight ? "#7a4499" : "#b896d4"

    property string cpuVal: "0%"
    property string ramVal: "0 / 16 GB"
    property string gpuTemp: "—°C"
    property var procList: []
    property string selectedPid: ""
    property string statusTxt: "Готов к работе ♡"

    Process {
        id: statsProc
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark; echo '---'; top -bn1 | awk '/Cpu\\(s\\)/ {printf \"%.0f%%\", 100-$8}'; echo '---'; free -h | awk '/Mem:/ {print $3 \" / \" $2}'; echo '---'; sensors 2>/dev/null | awk '/edge:/ {print $2; exit}' || echo '—°C'; echo '---'; ps -eo pid,pcpu,pmem,comm --sort=-%cpu | awk 'NR>1 && NR<=9 {print $1 \"|\" $2 \"%\" \"|\" $3 \"%\" \"|\" $4}'"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: (raw) => {
                let parts = raw.split("---\n")
                if (parts.length >= 5) {
                    win.theme = parts[0].trim()
                    win.cpuVal = parts[1].trim() || "0%"
                    win.ramVal = parts[2].trim() || "—"
                    win.gpuTemp = parts[3].trim() || "—°C"
                    let rows = parts[4].trim().split("\n").filter(r => r.includes("|"))
                    win.procList = rows.map(r => {
                        let c = r.split("|")
                        return { pid: c[0], cpu: c[1], mem: c[2], name: c[3] }
                    })
                }
            }
        }
    }

    Process {
        id: killProc
        onExited: { win.statusTxt = "Процесс завершён ♡"; statsProc.running = true }
    }

    Timer { interval: 2000; running: true; repeat: true; onTriggered: statsProc.running = true }
    Component.onCompleted: statsProc.running = true

    Rectangle {
        anchors.fill: parent
        color: win.bgMain; border.color: win.borderCol; border.width: 2

        // Шапка окна
        Rectangle {
            x: 2; y: 2; width: parent.width - 4; height: 28; color: win.headerBg
            Text { anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter } text: "📊 TASKMGR.EXE — Диспетчер задач over // DOSE v1.0"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
            Rectangle {
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                width: 20; height: 20; color: "#ff5c8a"; border.color: "#36124d"; border.width: 1
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
            }
        }

        Column {
            anchors { fill: parent; topMargin: 40; leftMargin: 16; rightMargin: 16; bottomMargin: 14 }
            spacing: 12

            // Карточки датчиков CPU / RAM / GPU
            Row {
                spacing: 12
                Rectangle {
                    width: 208; height: 64; color: win.bgCard; border.color: win.borderCol; border.width: 1
                    Column { anchors.centerIn: parent; spacing: 4
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "⚡ НАГРУЗКА CPU"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: win.cpuVal; color: win.accent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 18 } }
                    }
                }
                Rectangle {
                    width: 208; height: 64; color: win.bgCard; border.color: win.borderCol; border.width: 1
                    Column { anchors.centerIn: parent; spacing: 4
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "🧠 ПАМЯТЬ RAM"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: win.ramVal; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 15 } }
                    }
                }
                Rectangle {
                    width: 208; height: 64; color: win.bgCard; border.color: win.borderCol; border.width: 1
                    Column { anchors.centerIn: parent; spacing: 4
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "🔥 ТЕМП. GPU"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: win.gpuTemp; color: win.accent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 18 } }
                    }
                }
            }

            // Таблица процессов
            Rectangle {
                width: 648; height: 280; color: win.bgCard; border.color: win.borderCol; border.width: 1
                Column {
                    anchors { fill: parent; margins: 8 } spacing: 4
                    Row {
                        width: parent.width; height: 22
                        Text { width: 80; text: "PID"; color: win.accent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Text { width: 320; text: "ПРОЦЕСС"; color: win.accent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Text { width: 110; text: "CPU"; color: win.accent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        Text { width: 110; text: "RAM"; color: win.accent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    }
                    Repeater {
                        model: win.procList
                        Rectangle {
                            width: 630; height: 26
                            color: win.selectedPid === modelData.pid ? win.headerBg : "transparent"
                            Row {
                                anchors { fill: parent; leftMargin: 4 }
                                Text { width: 80; anchors.verticalCenter: parent.verticalCenter; text: modelData.pid; color: win.selectedPid === modelData.pid ? "#ffffff" : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                                Text { width: 320; anchors.verticalCenter: parent.verticalCenter; text: modelData.name; color: win.selectedPid === modelData.pid ? "#ffffff" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                                Text { width: 110; anchors.verticalCenter: parent.verticalCenter; text: modelData.cpu; color: win.selectedPid === modelData.pid ? "#ffffff" : win.accent; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                                Text { width: 110; anchors.verticalCenter: parent.verticalCenter; text: modelData.mem; color: win.selectedPid === modelData.pid ? "#ffffff" : win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.selectedPid = modelData.pid }
                        }
                    }
                }
            }

            // Нижняя строка действий
            Item {
                width: 648; height: 32
                Text { anchors.verticalCenter: parent.verticalCenter; text: win.statusTxt; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                Rectangle {
                    anchors.right: parent.right
                    width: 170; height: 30
                    color: win.selectedPid !== "" ? "#ff5c8a" : win.bgCard
                    border.color: win.borderCol; border.width: 1
                    Text { anchors.centerIn: parent; text: "✕ Снять задачу"; color: win.selectedPid !== "" ? "#ffffff" : win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                    MouseArea {
                        anchors.fill: parent; enabled: win.selectedPid !== ""; cursorShape: Qt.PointingHandCursor
                        onClicked: { killProc.command = ["kill", "-9", win.selectedPid]; killProc.running = true; win.selectedPid = "" }
                    }
                }
            }
        }
    }
}
