import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: start
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-winmenu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region { item: menuCard }

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"
    property string query: ""

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color bg: isLight ? "#fff5fc" : (isDusk ? "#24123b" : "#180b2b")
    readonly property color itemBg: isLight ? "#ffe8f6" : (isDusk ? "#321a52" : "#22103d")
    readonly property color hdr: isLight ? "#ff74c6" : (isDusk ? "#6b329c" : "#3d186e")
    readonly property color acc: isLight ? "#ff3ea5" : (isDusk ? "#ff94c8" : "#ff74c6")
    readonly property color acc2: isLight ? "#8a4fff" : (isDusk ? "#ffc478" : "#72ecff")
    readonly property color txt: isLight ? "#36124d" : "#fff0f8"
    readonly property color sub: isLight ? "#7a4499" : "#b896d4"

    readonly property var apps: [
        { icon: "🐚", name: start.isEn ? "Terminal (kitty)" : "Терминал (kitty)", cmd: ["kitty"] },
        { icon: "🌐", name: start.isEn ? "Browser (Firefox)" : "Браузер (Firefox)", cmd: ["firefox"] },
        { icon: "📁", name: start.isEn ? "Files (Thunar)" : "Файлы (Thunar)", cmd: ["thunar"] },
        { icon: "⚙",  name: start.isEn ? "Settings (SETTINGS.EXE)" : "Настройки (SETTINGS.EXE)", cmd: ["sh", "-c", "~/.local/bin/windose-settings"] },
        { icon: "🎀", name: start.isEn ? "KAngel Tamagotchi" : "Тамагочи KAngel", cmd: ["sh", "-c", "~/.local/bin/windose-pet"] },
        { icon: "📝", name: start.isEn ? "Sticky Memo (MEMO.EXE)" : "Блокнот (MEMO.EXE)", cmd: ["sh", "-c", "~/.local/bin/windose-memo"] },
        { icon: "🎮", name: start.isEn ? "Stream Clicker (CLICKER.EXE)" : "Кликер (CLICKER.EXE)", cmd: ["sh", "-c", "~/.local/bin/windose-clicker"] },
        { icon: "⌨",  name: start.isEn ? "Keybinds (KEYS // HELP.EXE)" : "Шпаргалка клавиш", cmd: ["sh", "-c", "~/.local/bin/windose-keys"] },
        { icon: "📊", name: start.isEn ? "Task Manager (TASKMGR.EXE)" : "Диспетчер задач", cmd: ["sh", "-c", "~/.local/bin/windose-taskmgr"] }
    ]

    Process {
        id: themeProc
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); start.theme = sp[0] || "dark"; if (sp[1]) start.lang = sp[1] } }
    }

    function launch(cmdArr) {
        Quickshell.execDetached(cmdArr)
        Qt.quit()
    }

        Process {
        id: liveThemePoll
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); if (sp[0] && start.theme !== sp[0]) start.theme = sp[0]; if (sp[1]) start.lang = sp[1] } }
    }
    Timer { interval: 600; running: true; repeat: true; onTriggered: { if (!liveThemePoll.running) liveThemePoll.running = true } }

    Component.onCompleted: { themeProc.running = true; searchBox.forceActiveFocus() }



    // Компактное окно Пуск в левом нижнем углу прямо над панелью
    Rectangle {
        id: menuCard
        x: 8
        y: Math.max(40, start.height - height - 46)
        width: 286; height: 416
        color: start.bg; border.color: start.acc; border.width: 2

        // Шапка с профилем
        Rectangle {
            x: 2; y: 2; width: parent.width - 4; height: 38; color: start.hdr
            Rectangle {
                x: 6; y: 5; width: 28; height: 28; color: start.bg; border.color: "#ffffff"; border.width: 1; clip: true
                Image { anchors.fill: parent; source: "file://" + start.home + "/.config/windose-profile/avatar.png"; fillMode: Image.PreserveAspectCrop }
            }
            Column {
                x: 42; anchors.verticalCenter: parent.verticalCenter
                Text { text: "ayanami  //  WINDOSE"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Text { text: "over // DOSE OS"; color: start.acc2; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
            }
            Rectangle {
                anchors { right: parent.right; rightMargin: 26; verticalCenter: parent.verticalCenter }
                width: 34; height: 18; color: start.itemBg; border.color: start.acc2; border.width: 1
                Text { anchors.centerIn: parent; text: start.isEn ? "EN" : "RU"; color: start.acc2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { let nl = start.isEn ? "ru" : "en"; start.lang = nl; Quickshell.execDetached([start.home + "/.local/bin/windose-lang", "set", nl]) } }
            }
            Text {
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
            }
        }

        // Строка поиска
        Rectangle {
            x: 10; y: 46; width: parent.width - 20; height: 26
            color: start.itemBg; border.color: start.acc2; border.width: 1
            Text {
                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                text: start.isEn ? "🔍 Search apps..." : "🔍 Найти программу..."
                color: start.sub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                visible: searchBox.text === ""
            }
            TextInput {
                id: searchBox
                anchors { fill: parent; leftMargin: 8; rightMargin: 8; topMargin: 5; bottomMargin: 5 }
                color: start.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                Keys.onEscapePressed: Qt.quit()
                onTextChanged: start.query = text.toLowerCase()
            }
        }

        // Список закреплённых программ
        ListView {
            anchors { left: parent.left; right: parent.right; top: parent.top; bottom: parent.bottom; topMargin: 78; bottomMargin: 38; leftMargin: 10; rightMargin: 10 }
            clip: true; spacing: 4
            model: start.apps.filter(a => start.query === "" || a.name.toLowerCase().indexOf(start.query) !== -1)

            delegate: Rectangle {
                width: ListView.view.width; height: 29
                color: ma.containsMouse ? start.hdr : start.itemBg
                border.color: ma.containsMouse ? start.acc : "transparent"; border.width: 1

                Row {
                    anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } spacing: 8
                    Text { text: modelData.icon; color: start.acc; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 } }
                    Text { text: modelData.name; color: ma.containsMouse ? "#ffffff" : start.txt; font { family: "JetBrainsMono Nerd Font"; bold: ma.containsMouse; pixelSize: 10 } }
                }

                MouseArea {
                    id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: start.launch(modelData.cmd)
                }
            }
        }

        // Нижняя мини-панель питания
        Row {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 10; rightMargin: 10; bottomMargin: 8 }
            spacing: 6
            Rectangle { width: 85; height: 24; color: start.itemBg; border.color: start.acc2; border.width: 1; Text { anchors.centerIn: parent; text: start.isEn ? "🔒 Lock" : "🔒 Блок"; color: start.acc2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: start.launch(["hyprlock"]) } }
            Rectangle { width: 85; height: 24; color: start.itemBg; border.color: "#ffb84d"; border.width: 1; Text { anchors.centerIn: parent; text: start.isEn ? "🔄 Reboot" : "🔄 Ребут"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: start.launch(["systemctl", "reboot"]) } }
            Rectangle { width: 84; height: 24; color: "#ff5c8a"; border.color: "#ffffff"; border.width: 1; Text { anchors.centerIn: parent; text: start.isEn ? "⏻ Off" : "⏻ Выкл"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: start.launch(["systemctl", "poweroff"]) } }
        }
    }
}
