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
    readonly property string openSfx: home + "/.local/share/ocr-overlay/clip-open.wav"

    property string currentTheme: "dark"
    property string activeTab: "personalization"
    property string accentColor: "#ff74c6"
    property string statusNote: ""

    readonly property bool isLight: currentTheme === "light"
    readonly property color bgMain: isLight ? "#f8f0ff" : (currentTheme === "dusk" ? "#1b1f3b" : "#1e1230")
    readonly property color bgSide: isLight ? "#efe2fa" : (currentTheme === "dusk" ? "#14172e" : "#160d24")
    readonly property color bgCard: isLight ? "#ffffff" : (currentTheme === "dusk" ? "#25294a" : "#27183d")
    readonly property color borderCol: isLight ? "#7e57c2" : (currentTheme === "dusk" ? "#4b3b6b" : "#4a2a75")
    readonly property color textMain: isLight ? "#2b1252" : (currentTheme === "dusk" ? "#f2d0a9" : "#f5ecff")
    readonly property color textSub: isLight ? "#6c489c" : (currentTheme === "dusk" ? "#d88c9a" : "#b388ff")

    Component.onCompleted: {
        Quickshell.execDetached(["pw-play", openSfx])
        readTheme.running = true
    }

    Process {
        id: readTheme
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark"]
        stdout: StdioCollector {
            onStreamFinished: win.currentTheme = text.trim() || "dark"
        }
    }

    function applyTheme(t) {
        currentTheme = t
        Quickshell.execDetached(["pw-play", hoverSfx])
        Quickshell.execDetached([home + "/.local/bin/windose-theme", t])
        statusNote = "Тема применена: " + t.toUpperCase()
    }

    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }

    // Лёгкое затемнение фона
    Rectangle { anchors.fill: parent; color: "#0c0417"; opacity: 0.45 }
    MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

    // Главное окно WINDOSE OS - Настройки
    Item {
        width: 860; height: 560
        anchors.centerIn: parent

        // Тень окна
        Rectangle { x: 8; y: 8; width: 860; height: 560; color: "#0c0417"; opacity: 0.7 }

        Rectangle {
            anchors.fill: parent
            color: win.bgMain
            border.color: win.accentColor
            border.width: 2

            // Верхний заголовок окна (Titlebar)
            Rectangle {
                id: titleBar
                x: 2; y: 2; width: parent.width - 4; height: 30
                color: win.bgSide

                Row {
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Text {
                        text: "♡"
                        color: win.accentColor
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
                    }
                    Text {
                        text: "WINDOSE OS — Настройки и персонализация"
                        color: win.textMain
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                }

                // Кнопки окна справа (- □ ×)
                Row {
                    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 10
                    Text { text: "─"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 } }
                    Text { text: "□"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 } }
                    Text {
                        text: "×"
                        color: closeMa.containsMouse ? "#ff3b8d" : win.textMain
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 14 }
                        MouseArea {
                            id: closeMa; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: Qt.quit()
                        }
                    }
                }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: win.borderCol }
            }

            // Левый сайдбар (220px)
            Rectangle {
                id: sideBar
                x: 2; y: 32; width: 224; height: parent.height - 34
                color: win.bgSide

                // Профиль пользователя / KAngel
                Row {
                    x: 16; y: 16; spacing: 12
                    Rectangle {
                        width: 42; height: 42
                        color: win.accentColor
                        border.color: win.borderCol; border.width: 2
                        clip: true
                        Image {
                            anchors.fill: parent; anchors.margins: 2
                            fillMode: Image.PreserveAspectCrop
                            source: "file://" + win.home + "/.local/share/windose-jine/" + (win.isLight ? "calm.png" : "night.png")
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            text: "KAngel"
                            color: win.textMain
                            font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
                        }
                        Text {
                            text: "WINDOSE Local"
                            color: win.textSub
                            font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                        }
                    }
                }

                // Поле поиска (декоративно-рабочее)
                Rectangle {
                    x: 14; y: 72; width: 196; height: 28
                    color: win.bgCard
                    border.color: win.accentColor; border.width: 1
                    Row {
                        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 6
                        Text { text: "⌕"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                        Text { text: "Поиск настроек..."; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                    }
                }

                // Список разделов
                Column {
                    x: 10; y: 114; width: 204; spacing: 4

                    Repeater {
                        model: [
                            { id: "personalization", icon: "🎨", name: "Персонализация" },
                            { id: "companion",       icon: "💬", name: "Компаньон JINE" },
                            { id: "system",          icon: "⚙",  name: "Система и бэкап" },
                            { id: "about",           icon: "♡",  name: "О сборке WINDOSE" }
                        ]
                        delegate: Rectangle {
                            readonly property bool sel: win.activeTab === modelData.id
                            width: 204; height: 34
                            color: sel ? (win.isLight ? "#e2ccf7" : "#321f4d") : (navMa.containsMouse ? win.bgCard : "transparent")
                            border.color: sel ? win.accentColor : "transparent"
                            border.width: 1

                            // Активная полоска слева
                            Rectangle {
                                visible: sel
                                x: 2; y: 6; width: 3; height: 22
                                color: win.accentColor
                            }

                            Row {
                                anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                                spacing: 10
                                Text { text: modelData.icon; color: sel ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                                Text { text: modelData.name; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: sel; pixelSize: 11 } }
                            }

                            MouseArea {
                                id: navMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onEntered: Quickshell.execDetached(["pw-play", win.hoverSfx])
                                onClicked: win.activeTab = modelData.id
                            }
                        }
                    }
                }

                Rectangle { anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: 1; color: win.borderCol }
            }

            // Правая основная область контента
            Item {
                x: 244; y: 46; width: parent.width - 262; height: parent.height - 62

                // ================= ВКЛАДКА 1: ПЕРСОНАЛИЗАЦИЯ =================
                Column {
                    visible: win.activeTab === "personalization"
                    anchors.fill: parent
                    spacing: 14

                    // Хлебные крошки
                    Row {
                        spacing: 8
Text { text: "Персонализация"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Цвета и темы"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
Text {
text: "Выбери тему рабочего стола (Desktop skin) — перекрашивает обои, бар, терминал и виджеты:"
color: win.textSub
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
}
// 3 карточки пресетов с пиксельными миниатюрами интерфейса
Row {
spacing: 14
// Карточка 1: KANGEL DAY
Rectangle {
readonly property bool sel: win.currentTheme === "light"
width: 190; height: 146
color: win.bgCard
border.color: sel ? win.accentColor : win.borderCol
border.width: sel ? 2 : 1
// Миниатюра светлого рабочего стола
Rectangle {
x: 10; y: 10; width: 170; height: 92
color: "#d9ecff"; border.color: "#b388ff"; border.width: 1
// Облачка на миниатюре
Rectangle { x: 24; y: 18; width: 46; height: 16; radius: 8; color: "#ffffff" }
Rectangle { x: 104; y: 28; width: 52; height: 18; radius: 9; color: "#ffffff" }
// Мини-окно
Rectangle { x: 46; y: 34; width: 78; height: 42; color: "#f8f0ff"; border.color: "#ff74c6"; border.width: 1 }
Rectangle { x: 46; y: 34; width: 78; height: 8; color: "#ff74c6" }
// Мини-бар
Rectangle { x: 0; y: 82; width: 170; height: 10; color: "#e8d7f5" }
}
Text {
anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 }
text: "☀ KANGEL DAY"
color: sel ? win.accentColor : win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
Text {
anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
text: "Пастель и облака"
color: win.textSub
font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 }
}
MouseArea {
anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: win.applyTheme("light")
}
}
// Карточка 2: AME NIGHT
Rectangle {
readonly property bool sel: win.currentTheme === "dark"
width: 190; height: 146
color: win.bgCard
border.color: sel ? win.accentColor : win.borderCol
border.width: sel ? 2 : 1
// Миниатюра ночного рабочего стола
Rectangle {
x: 10; y: 10; width: 170; height: 92
color: "#140824"; border.color: "#4a2a75"; border.width: 1
// Луна на миниатюре
Rectangle { x: 132; y: 14; width: 20; height: 20; radius: 10; color: "#fff0fc" }
Rectangle { x: 139; y: 12; width: 18; height: 18; radius: 9; color: "#140824" }
// Мини-окно
Rectangle { x: 36; y: 30; width: 84; height: 46; color: "#24163b"; border.color: "#ff74c6"; border.width: 1 }
Rectangle { x: 36; y: 30; width: 84; height: 8; color: "#ff74c6" }
// Мини-бар
Rectangle { x: 0; y: 82; width: 170; height: 10; color: "#180e29" }
}
Text {
anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 }
text: "☾ AME NIGHT"
color: sel ? win.accentColor : win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
Text {
anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
text: "Неон, луна и звёзды"
color: win.textSub
font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 }
}
MouseArea {
anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: win.applyTheme("dark")
}
}
// Карточка 3: DUSK PIXEL
Rectangle {
readonly property bool sel: win.currentTheme === "dusk"
width: 190; height: 146
color: win.bgCard
border.color: sel ? win.accentColor : win.borderCol
border.width: sel ? 2 : 1
// Миниатюра закатного пейзажа
Rectangle {
x: 10; y: 10; width: 170; height: 92
color: "#1b1f3b"; border.color: "#4b3b6b"; border.width: 1
// Закатная полоса горизонта
Rectangle { x: 0; y: 42; width: 170; height: 14; color: "#d88c9a" }
Rectangle { x: 0; y: 56; width: 170; height: 26; color: "#14284b" }
// Мини-окно
Rectangle { x: 42; y: 26; width: 82; height: 44; color: "#1b1f3b"; border.color: "#f2d0a9"; border.width: 1 }
Rectangle { x: 42; y: 26; width: 82; height: 8; color: "#d88c9a" }
// Мини-бар
Rectangle { x: 0; y: 82; width: 170; height: 10; color: "#14172e" }
}
Text {
anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 }
text: "🌅 DUSK PIXEL"
color: sel ? win.accentColor : win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
Text {
anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
text: "Закатный горизонт"
color: win.textSub
font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 }
}
MouseArea {
anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: win.applyTheme("dusk")
}
}
}
// Блок параметров (как нижние плашки на скриншоте)
Rectangle {
width: 598; height: 52
color: win.bgCard; border.color: win.borderCol; border.width: 1
Text {
x: 16; anchors.verticalCenter: parent.verticalCenter
text: "Режим отображения (Mode)"
color: win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
Row {
anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
spacing: 8
Repeater {
model: [
{ id: "light", label: "☀ Light" },
{ id: "dark",  label: "☾ Dark" },
{ id: "dusk",  label: "🌅 Dusk" }
]
delegate: Rectangle {
readonly property bool active: win.currentTheme === modelData.id
width: 78; height: 28
color: active ? win.accentColor : win.bgSide
border.color: win.borderCol; border.width: 1
Text {
anchors.centerIn: parent
text: modelData.label
color: active ? "#140824" : win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: active; pixelSize: 10 }
}
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: win.applyTheme(modelData.id)
}
}
}
}
}
// Выбор акцентного цвета окна настроек
Rectangle {
width: 598; height: 52
color: win.bgCard; border.color: win.borderCol; border.width: 1
Text {
x: 16; anchors.verticalCenter: parent.verticalCenter
text: "Акцентный цвет интерфейса (Accent)"
color: win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
Row {
anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
spacing: 10
Repeater {
model: ["#ff74c6", "#72ecff", "#b388ff", "#d88c9a", "#ff3b8d"]
delegate: Rectangle {
width: 24; height: 24
color: modelData
border.color: win.accentColor === modelData ? "#ffffff" : win.borderCol
border.width: win.accentColor === modelData ? 2 : 1
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
win.accentColor = modelData
Quickshell.execDetached(["pw-play", win.hoverSfx])
}
}
}
}
}
}
// Быстрые действия внизу
Row {
spacing: 12
Rectangle {
width: 220; height: 34
color: win.accentColor; border.color: win.borderCol; border.width: 1
Text {
anchors.centerIn: parent
text: "▶ Запустить гид по бару"
color: "#140824"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
Quickshell.execDetached(["setsid", "-f", "qs", "-p", win.home + "/.local/share/windose-start/tutorial.qml"])
Qt.quit()
}
}
}
Text {
anchors.verticalCenter: parent.verticalCenter
text: win.statusNote
color: win.accentColor
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
}
}
// ================= ВКЛАДКА 2: КОМПАНЬОН JINE =================
Column {
visible: win.activeTab === "companion"
anchors.fill: parent
spacing: 14
Text { text: "Компаньон JINE // KAngel AI"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Тестирование реплик и звукового движка в стиле Undertale:"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
Row {
spacing: 12
Repeater {
model: [
{ cmd: "idle", label: "💬 Случайная фраза" },
{ cmd: "shot_wait", label: "💢 Ревность (скрин)" },
{ cmd: "shot_good", label: "♡ Похвала (скрин)" }
]
delegate: Rectangle {
width: 185; height: 42
color: win.bgCard; border.color: win.accentColor; border.width: 1
Text { anchors.centerIn: parent; text: modelData.label; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: Quickshell.execDetached([win.home + "/.local/bin/windose-say", modelData.cmd])
}
}
}
}
}
// ================= ВКЛАДКА 3: СИСТЕМА И БЭКАП =================
Column {
visible: win.activeTab === "system"
anchors.fill: parent
spacing: 14
Text { text: "Система и синхронизация"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Rectangle {
width: 598; height: 64
color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 4
Text { text: "Синхронизировать настройки с ~/windose-dots"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Копирует актуальные виджеты, скрипты и темы в локальный репозиторий"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 130; height: 32; color: win.accentColor
Text { anchors.centerIn: parent; text: "💾 Сохранить"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
Quickshell.execDetached(["sh", "-c", "cp -r ~/.local/share/windose-* ~/.local/bin/windose-* ~/windose-dots/ 2>/dev/null"])
win.statusNote = "Сохранено в ~/windose-dots!"
}
}
}
}
}
// ================= ВКЛАДКА 4: О СБОРКЕ =================
Column {
visible: win.activeTab === "about"
anchors.fill: parent
spacing: 12
Text { text: "WINDOSE OS // KAngel Hyprland Rice"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Версия среды: 2.06 (QuickShell + Hyprland)\nРазрешение: 2560x1080 Ultrawide\nРепозиторий: extrasensoric/windose-dots"; color: win.textSub; lineHeight: 1.4; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 } }
}
}
}
}
}
