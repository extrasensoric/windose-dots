import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

FloatingWindow {
    id: win
    visible: true
    title: "KEYS // HELP.EXE"
    implicitWidth: 520
    implicitHeight: 500
    color: "transparent"

    property string theme: "dark"
    property string query: ""

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color bg: isLight ? "#fff5fc" : (isDusk ? "#24123b" : "#180b2b")
    readonly property color card: isLight ? "#ffe8f6" : (isDusk ? "#321a52" : "#22103d")
    readonly property color hdr: isLight ? "#ff74c6" : (isDusk ? "#6b329c" : "#3d186e")
    readonly property color acc: isLight ? "#ff3ea5" : (isDusk ? "#ff94c8" : "#f498cc")
    readonly property color acc2: isLight ? "#8a4fff" : (isDusk ? "#ffc478" : "#72ecff")
    readonly property color txt: isLight ? "#36124d" : "#fff0f8"
    readonly property color sub: isLight ? "#7a4499" : "#b896d4"

    readonly property var shortcuts: [
        { key: "Super + T", desc: "Открыть терминал (kitty)", cat: "Система" },
        { key: "Super + R", desc: "Пиксельный лаунчер приложений (LAUNCHER.EXE)", cat: "Система" },
        { key: "Super + E", desc: "Файловый менеджер (Thunar)", cat: "Система" },
        { key: "Super + B", desc: "Браузер (Firefox)", cat: "Система" },
        { key: "Super + H", desc: "Эта шпаргалка по клавишам (KEYS // HELP.EXE)", cat: "Система" },
        { key: "Super + G", desc: "Открыть / скрыть тамагочи KAngel", cat: "over // DOSE" },
        { key: "Super + N", desc: "Пиксельный стикер-блокнот (MEMO.EXE)", cat: "over // DOSE" },
        { key: "Super + M", desc: "Аркадный кликер стримов (CLICKER.EXE)", cat: "over // DOSE" },
        { key: "Super + Shift + S", desc: "Скриншот области + распознавание текста (OCR)", cat: "Утилиты" },
        { key: "Super + Shift + V", desc: "История буфера обмена (cliphist)", cat: "Утилиты" },
        { key: "Ctrl + Shift + Esc", desc: "Диспетчер задач (TASKMGR.EXE)", cat: "Утилиты" },
        { key: "Super + Q", desc: "Закрыть активное окно", cat: "Окна" },
        { key: "Super + F", desc: "Полноэкранный режим", cat: "Окна" },
        { key: "Super + V", desc: "Плавающий режим окна (Float)", cat: "Окна" },
        { key: "Super + 1..5", desc: "Переключение рабочих столов", cat: "Окна" },
        { key: "Super + L", desc: "Экран блокировки (hyprlock)", cat: "Питание" },
        { key: "Super + X", desc: "Меню питания и выхода (EXIT.EXE)", cat: "Питание" },
        { key: "Super + Shift + Q", desc: "Мгновенный выход из Hyprland", cat: "Питание" },
        { key: "Super + Shift + R", desc: "Перезагрузить конфиг Hyprland", cat: "Питание" }
    ]

    Process {
        id: themeProc
        command: ["sh", "-c", "cat ~/.config/windose-theme 2>/dev/null || echo dark"]
        stdout: StdioCollector { onStreamFinished: win.theme = text.trim() || "dark" }
    }

    Component.onCompleted: { themeProc.running = true; searchInp.forceActiveFocus() }

    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }

    Rectangle {
        anchors.fill: parent
        color: win.bg; border.color: win.acc; border.width: 2
        Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#ffffff"; opacity: 0.65 }
        Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#ffffff"; opacity: 0.65 }

        // Шапка
        Rectangle {
            x: 4; y: 4; width: parent.width - 8; height: 26; color: win.hdr
            Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "⌨ KEYS // HELP.EXE — Шпаргалка over // DOSE"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
            Rectangle {
                anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                width: 18; height: 18; color: "#ff5c8a"; border.color: "#36124d"; border.width: 1
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
            }
        }

        // Поле поиска
        Rectangle {
            x: 12; y: 38; width: parent.width - 24; height: 32
            color: win.card; border.color: win.acc2; border.width: 1
            Text {
                anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                text: "🔍 Поиск по клавише или действию (напр. терминал, скрин, Super+T)..."
                color: win.sub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                visible: searchInp.text === ""
            }
            TextInput {
                id: searchInp
                anchors { fill: parent; leftMargin: 10; rightMargin: 10; topMargin: 7; bottomMargin: 7 }
                color: win.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                onTextChanged: win.query = text.toLowerCase()
            }
        }

        // Список клавиш
        ListView {
            anchors { fill: parent; topMargin: 78; leftMargin: 12; rightMargin: 12; bottomMargin: 32 }
            clip: true; spacing: 5
            model: win.shortcuts.filter(item =>
                win.query === "" ||
                item.key.toLowerCase().indexOf(win.query) !== -1 ||
                item.desc.toLowerCase().indexOf(win.query) !== -1 ||
                item.cat.toLowerCase().indexOf(win.query) !== -1
            )

            delegate: Rectangle {
                width: ListView.view.width; height: 32
                color: win.card; border.color: win.hdr; border.width: 1

                Rectangle {
                    x: 6; anchors.verticalCenter: parent.verticalCenter
                    width: 146; height: 22; color: win.bg; border.color: win.acc; border.width: 1
                    Text { anchors.centerIn: parent; text: modelData.key; color: win.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                }

                Text {
                    x: 162; anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 230; elide: Text.ElideRight
                    text: modelData.desc; color: win.txt
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                }

                Text {
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: modelData.cat; color: win.acc2
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 }
                }
            }
        }

        Text {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
            text: "Нажми ESC или Super + H, чтобы закрыть шпаргалку ♡"
            color: win.sub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
        }
    }
}
