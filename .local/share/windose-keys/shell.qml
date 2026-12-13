import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: win
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-keys"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region { item: card }

    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"
    property string query: ""

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color bg: isLight ? "#fff5fc" : (isDusk ? "#24123b" : "#180b2b")
    readonly property color itemBg: isLight ? "#ffe8f6" : (isDusk ? "#321a52" : "#22103d")
    readonly property color hdr: isLight ? "#ff74c6" : (isDusk ? "#6b329c" : "#3d186e")
    readonly property color acc: isLight ? "#ff3ea5" : (isDusk ? "#ff94c8" : "#f498cc")
    readonly property color acc2: isLight ? "#8a4fff" : (isDusk ? "#ffc478" : "#72ecff")
    readonly property color txt: isLight ? "#36124d" : "#fff0f8"
    readonly property color sub: isLight ? "#7a4499" : "#b896d4"

    readonly property var shortcuts: [
        { key: "Super + Space", desc: (win.isEn ? "Minimalist Start Menu (WINDOSE // START)" : "Минималистичный Пуск (WINDOSE // START)"), cat: "Система" },
        { key: "Super + W", desc: (win.isEn ? "Desktop Audio Visualizer (WAVE.EXE)" : "Аудио-визуализатор (WAVE.EXE)"), cat: "over // DOSE" },
        { key: "ЛКМ по VOL", desc: (win.isEn ? "Speaker & Mic Mixer (MIXER.EXE)" : "Микшер динамиков и микрофона (MIXER.EXE)"), cat: "Панель" },
        { key: "ПКМ по VOL", desc: (win.isEn ? "Quick Audio Mute / Unmute" : "Быстрый Mute / Unmute звука"), cat: "Панель" },
        { key: "Клик по часам", desc: (win.isEn ? "Holiday Planner Calendar" : "Календарь с розовыми праздниками"), cat: "Панель" },
        { key: "Super + T", desc: (win.isEn ? "Open Terminal (kitty)" : "Открыть терминал (kitty)"), cat: "Система" },
        { key: "Win (одиночное нажатие)", desc: (win.isEn ? "Minimalist Start Menu (WINDOSE // START)" : "Минималистичный Пуск (WINDOSE // START)"), cat: "Система" },
        { key: "Super + R", desc: "Полный лаунчер приложений (LAUNCHER.EXE)", cat: "Система" },
        { key: "Super + E", desc: "Файловый менеджер (Thunar)", cat: "Система" },
        { key: "Super + B", desc: "Браузер (Firefox)", cat: "Система" },
        { key: "Super + H", desc: "Эта шпаргалка (KEYS // HELP.EXE)", cat: "Система" },
        { key: "Super + G", desc: "Открыть / скрыть тамагочи KAngel", cat: "over // DOSE" },
        { key: "Super + N", desc: "Пиксельный блокнот (MEMO.EXE)", cat: "over // DOSE" },
        { key: "Super + M", desc: "Аркадный кликер (CLICKER.EXE)", cat: "over // DOSE" },
        { key: "Super + Shift + S", desc: "Скриншот области + OCR текста", cat: "Утилиты" },
        { key: "Super + Shift + V", desc: (win.isEn ? "Clipboard History (cliphist)" : "История буфера обмена (cliphist)"), cat: "Утилиты" },
        { key: "Ctrl + Shift + Esc", desc: "Диспетчер задач (TASKMGR.EXE)", cat: "Утилиты" },
        { key: "Super + Q", desc: (win.isEn ? "Close Active Window" : "Закрыть активное окно"), cat: "Окна" },
        { key: "Super + F", desc: (win.isEn ? "Toggle Fullscreen" : "Полноэкранный режим"), cat: "Окна" },
        { key: "Super + V", desc: "Плавающий режим окна (Float)", cat: "Окна" },
        { key: "Super + 1..5", desc: "Переключение рабочих столов", cat: "Окна" },
        { key: "Super + L", desc: (win.isEn ? "Lock Screen (hyprlock)" : "Экран блокировки (hyprlock)"), cat: "Питание" },
        { key: "Super + X", desc: "Меню питания и выхода (EXIT.EXE)", cat: "Питание" },
        { key: "Super + Shift + Q", desc: "Мгновенный выход из Hyprland", cat: "Питание" },
        { key: "Super + Shift + R", desc: (win.isEn ? "Reload Hyprland Config" : "Перезагрузить конфиг Hyprland"), cat: "Питание" }
    ]

    Process {
        id: themeProc
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); win.theme = sp[0] || "dark"; if (sp[1]) win.lang = sp[1] } }
    }

        Process {
        id: liveThemePoll
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); if (sp[0] && win.theme !== sp[0]) win.theme = sp[0]; if (sp[1]) win.lang = sp[1] } }
    }
    Timer { interval: 600; running: true; repeat: true; onTriggered: { if (!liveThemePoll.running) liveThemePoll.running = true } }

    Component.onCompleted: { themeProc.running = true; searchInp.forceActiveFocus() }

    Rectangle {
        id: card
        x: Math.max(40, (win.width - width) / 2)
        y: Math.max(40, (win.height - height) / 2)
        width: 520; height: 480
        color: win.bg; border.color: win.acc; border.width: 2

        // Шапка с перетаскиванием мышкой
        Rectangle {
            x: 2; y: 2; width: parent.width - 4; height: 24; color: win.hdr
            Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "⌨ KEYS // HELP.EXE — Шпаргалка over // DOSE"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            MouseArea {
                anchors { fill: parent; rightMargin: 24 }
                cursorShape: Qt.SizeAllCursor
                property real sx: 0; property real sy: 0
                onPressed: (m) => { sx = m.x; sy = m.y }
                onPositionChanged: (m) => {
                    card.x = Math.max(0, Math.min(win.width - card.width, card.x + m.x - sx))
                    card.y = Math.max(0, Math.min(win.height - card.height, card.y + m.y - sy))
                }
            }
            Rectangle {
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                width: 16; height: 16; color: "#ff5c8a"
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
            }
        }

        // Поиск
        Rectangle {
            x: 12; y: 34; width: parent.width - 24; height: 30
            color: win.itemBg; border.color: win.acc2; border.width: 1
            Text {
                anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                text: "🔍 Поиск по клавише или действию (напр. терминал, Super+T)..."
                color: win.sub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                visible: searchInp.text === ""
            }
            TextInput {
                id: searchInp
                anchors { fill: parent; leftMargin: 10; rightMargin: 10; topMargin: 6; bottomMargin: 6 }
                color: win.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                Keys.onEscapePressed: Qt.quit()
                onTextChanged: win.query = text.toLowerCase()
            }
        }

        // Список клавиш
        ListView {
            anchors { fill: parent; topMargin: 72; leftMargin: 12; rightMargin: 12; bottomMargin: 28 }
            clip: true; spacing: 5
            model: win.shortcuts.filter(item =>
                win.query === "" ||
                item.key.toLowerCase().indexOf(win.query) !== -1 ||
                item.desc.toLowerCase().indexOf(win.query) !== -1 ||
                item.cat.toLowerCase().indexOf(win.query) !== -1
            )

            delegate: Rectangle {
                width: ListView.view.width; height: 30
                color: win.itemBg; border.color: win.hdr; border.width: 1

                Rectangle {
                    x: 6; anchors.verticalCenter: parent.verticalCenter
                    width: 146; height: 20; color: win.bg; border.color: win.acc; border.width: 1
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
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 7 }
            text: "Тащи за шапку мышкой • Нажми ESC или Super + H, чтобы закрыть ♡"
            color: win.sub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 }
        }
    }
}
