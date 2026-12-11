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

    property int curRounding: 0
    property string curGaps: "6/12"
    property bool sfxMuted: false
    property string curSfxPack: "soft"
    property string sayFreq: "20m"
    property bool idleActive: true

    readonly property bool isLight: currentTheme === "light"
    readonly property color bgMain: isLight ? "#f8f0ff" : (currentTheme === "dusk" ? "#1b1f3b" : "#1e1230")
    readonly property color bgSide: isLight ? "#efe2fa" : (currentTheme === "dusk" ? "#14172e" : "#160d24")
    readonly property color bgCard: isLight ? "#ffffff" : (currentTheme === "dusk" ? "#25294a" : "#27183d")
    readonly property color borderCol: isLight ? "#7e57c2" : (currentTheme === "dusk" ? "#4b3b6b" : "#4a2a75")
    readonly property color textMain: isLight ? "#2b1252" : (currentTheme === "dusk" ? "#f2d0a9" : "#f5ecff")
    readonly property color textSub: isLight ? "#6c489c" : (currentTheme === "dusk" ? "#d88c9a" : "#b388ff")

    Component.onCompleted: {
        readState.running = true
    }

    Process {
        id: readState
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark; echo '---'; [ -f ~/.config/windose-mute ] && echo 1 || echo 0; echo '---'; pgrep -x hypridle >/dev/null && echo 1 || echo 0"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.split("---")
                win.currentTheme = (p[0] || "dark").trim()
                win.sfxMuted = ((p[1] || "0").trim() === "1")
                win.idleActive = ((p[2] || "1").trim() === "1")
                if (!win.sfxMuted) Quickshell.execDetached([win.home + "/.local/bin/windose-sfx", "open"])
            }
        }
    }

    function playHover() {
        if (!sfxMuted) Quickshell.execDetached([home + "/.local/bin/windose-sfx", "hover"])
    }

    function applyTheme(t) {
        currentTheme = t
        playHover()
        Quickshell.execDetached([home + "/.local/bin/windose-theme", t])
        statusNote = "Тема: " + t.toUpperCase()
    }

    function setRounding(r) {
        curRounding = r
        playHover()
        Quickshell.execDetached(["sh", "-c", "sed -i 's/rounding = [0-9]*/rounding = " + r + "/' ~/.config/hypr/settings/appearance.lua && hyprctl reload >/dev/null"])
        statusNote = "Скругление окон: " + r + "px"
    }

    function setGaps(gi, go, label) {
        curGaps = label
        playHover()
        Quickshell.execDetached(["sh", "-c", "sed -i 's/gaps_in = [0-9]*/gaps_in = " + gi + "/; s/gaps_out = [0-9]*/gaps_out = " + go + "/' ~/.config/hypr/settings/appearance.lua && hyprctl reload >/dev/null"])
        statusNote = "Отступы окон: " + label
    }

    function setSfxPack(pk, label) {
        curSfxPack = pk
        sfxMuted = false
        Quickshell.execDetached(["sh", "-c", "rm -f ~/.config/windose-mute && echo '" + pk + "' > ~/.config/windose-sfx-pack && ~/.local/bin/windose-sfx open"])
        statusNote = "Звуковой пак: " + label
    }

    function toggleSfx() {
        sfxMuted = !sfxMuted
        if (sfxMuted) {
            Quickshell.execDetached(["touch", home + "/.config/windose-mute"])
            statusNote = "Звуки интерфейса: ВЫКЛ"
        } else {
            Quickshell.execDetached(["rm", "-f", home + "/.config/windose-mute"])
            Quickshell.execDetached([home + "/.local/bin/windose-sfx", "hover"])
            statusNote = "Звуки интерфейса: ВКЛ"
        }
    }

    function setSayInterval(val, label) {
        sayFreq = val
        playHover()
        if (val === "off") {
            Quickshell.execDetached(["systemctl", "--user", "stop", "windose-say.timer"])
            statusNote = "Реплики KAngel: отключены"
        } else {
            Quickshell.execDetached(["sh", "-c", "sed -i 's/OnUnitActiveSec=.*/OnUnitActiveSec=" + val + "/' ~/.config/systemd/user/windose-say.timer && systemctl --user daemon-reload && systemctl --user restart windose-say.timer"])
            statusNote = "Интервал фраз: " + label
        }
    }

    function toggleIdle() {
        idleActive = !idleActive
        playHover()
        if (idleActive) {
            Quickshell.execDetached(["setsid", "-f", "hypridle"])
            statusNote = "Автоблокировка АФК: ВКЛ"
        } else {
            Quickshell.execDetached(["pkill", "-x", "hypridle"])
            statusNote = "Автоблокировка АФК: ВЫКЛ (режим игры)"
        }
    }

    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }

    Rectangle { anchors.fill: parent; color: "#0c0417"; opacity: 0.45 }
    MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

    // Главное окно WINDOSE OS - Настройки (880x580)
    Item {
        width: 880; height: 580
        anchors.centerIn: parent

        Rectangle { x: 8; y: 8; width: 880; height: 580; color: "#0c0417"; opacity: 0.7 }

        Rectangle {
            anchors.fill: parent
            color: win.bgMain
            border.color: win.accentColor
            border.width: 2

            // Titlebar
            Rectangle {
                id: titleBar
                x: 2; y: 2; width: parent.width - 4; height: 30
                color: win.bgSide

                Row {
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Text { text: "♡"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 } }
                    Text { text: "WINDOSE OS — Центр управления системой"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                }

                Row {
                    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 10
                    Text { text: "─"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 } }
                    Text { text: "□"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 } }
                    Text {
                        text: "×"
                        color: closeMa.containsMouse ? "#ff3b8d" : win.textMain
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 14 }
                        MouseArea { id: closeMa; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                    }
                }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: win.borderCol }
            }

            // Левый сайдбар
            Rectangle {
                id: sideBar
                x: 2; y: 32; width: 226; height: parent.height - 34
                color: win.bgSide

                Row {
                    x: 16; y: 16; spacing: 12
                    Rectangle {
                        width: 42; height: 42; color: win.accentColor; border.color: win.borderCol; border.width: 2; clip: true
                        Image {
                            anchors.fill: parent; anchors.margins: 2; fillMode: Image.PreserveAspectCrop
                            source: "file://" + win.home + "/.local/share/windose-jine/" + (win.isLight ? "calm.png" : "night.png")
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter; spacing: 2
                        Text { text: "KAngel"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 } }
                        Text { text: "WINDOSE Control"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                    }
                }

                Column {
                    x: 10; y: 78; width: 206; spacing: 4
                    Repeater {
                        model: [
                            { id: "personalization", icon: "🎨", name: "Персонализация" },
                            { id: "windows",         icon: "🪟", name: "Окна и Hyprland" },
                            { id: "companion",       icon: "💬", name: "Компаньон и звук" },
                            { id: "system",          icon: "⚙",  name: "Система и бэкап" }
                        ]
                        delegate: Rectangle {
                            readonly property bool sel: win.activeTab === modelData.id
                            width: 206; height: 36
                            color: sel ? (win.isLight ? "#e2ccf7" : "#321f4d") : (navMa.containsMouse ? win.bgCard : "transparent")
                            border.color: sel ? win.accentColor : "transparent"; border.width: 1

                            Rectangle { visible: sel; x: 2; y: 6; width: 3; height: 24; color: win.accentColor }

                            Row {
                                anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                                spacing: 10
                                Text { text: modelData.icon; color: sel ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                                Text { text: modelData.name; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: sel; pixelSize: 11 } }
                            }

                            MouseArea {
id: navMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onEntered: win.playHover()
onClicked: { win.activeTab = modelData.id; win.statusNote = "" }
}
}
}
}
// Статус-бар внизу сайдбара
Text {
x: 16; anchors { bottom: parent.bottom; bottomMargin: 14 }
width: 194; wrapMode: Text.WordWrap
text: win.statusNote || "WINDOSE OS v2.06\n[ESC] — закрыть"
color: win.statusNote ? win.accentColor : win.textSub
font { family: "JetBrainsMono Nerd Font"; bold: win.statusNote !== ""; pixelSize: 10 }
}
Rectangle { anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: 1; color: win.borderCol }
}
// Правая область контента
Item {
x: 246; y: 46; width: parent.width - 264; height: parent.height - 62
// ================= 1. ПЕРСОНАЛИЗАЦИЯ =================
Column {
visible: win.activeTab === "personalization"
anchors.fill: parent; spacing: 14
Row {
spacing: 8
Text { text: "Персонализация"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Цвета и темы"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
// 3 карточки тем
Row {
spacing: 14
// KANGEL DAY
Rectangle {
readonly property bool sel: win.currentTheme === "light"
width: 196; height: 146; color: win.bgCard
border.color: sel ? win.accentColor : win.borderCol; border.width: sel ? 2 : 1
Rectangle {
x: 10; y: 10; width: 176; height: 92; color: "#d9ecff"; border.color: "#b388ff"; border.width: 1
Rectangle { x: 24; y: 18; width: 46; height: 16; radius: 8; color: "#ffffff" }
Rectangle { x: 108; y: 28; width: 52; height: 18; radius: 9; color: "#ffffff" }
Rectangle { x: 48; y: 34; width: 78; height: 42; color: "#f8f0ff"; border.color: "#ff74c6"; border.width: 1 }
Rectangle { x: 48; y: 34; width: 78; height: 8; color: "#ff74c6" }
Rectangle { x: 0; y: 82; width: 176; height: 10; color: "#e8d7f5" }
}
Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 } text: "☀ KANGEL DAY"; color: sel ? win.accentColor : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } text: "Пастель и облака"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.applyTheme("light") }
}
// AME NIGHT
Rectangle {
readonly property bool sel: win.currentTheme === "dark"
width: 196; height: 146; color: win.bgCard
border.color: sel ? win.accentColor : win.borderCol; border.width: sel ? 2 : 1
Rectangle {
x: 10; y: 10; width: 176; height: 92; color: "#140824"; border.color: "#4a2a75"; border.width: 1
Rectangle { x: 136; y: 14; width: 20; height: 20; radius: 10; color: "#fff0fc" }
Rectangle { x: 143; y: 12; width: 18; height: 18; radius: 9; color: "#140824" }
Rectangle { x: 38; y: 30; width: 84; height: 46; color: "#24163b"; border.color: "#ff74c6"; border.width: 1 }
Rectangle { x: 38; y: 30; width: 84; height: 8; color: "#ff74c6" }
Rectangle { x: 0; y: 82; width: 176; height: 10; color: "#180e29" }
}
Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 } text: "☾ AME NIGHT"; color: sel ? win.accentColor : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } text: "Неон, луна и звёзды"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.applyTheme("dark") }
}
// DUSK PIXEL
Rectangle {
readonly property bool sel: win.currentTheme === "dusk"
width: 196; height: 146; color: win.bgCard
border.color: sel ? win.accentColor : win.borderCol; border.width: sel ? 2 : 1
Rectangle {
x: 10; y: 10; width: 176; height: 92; color: "#1b1f3b"; border.color: "#4b3b6b"; border.width: 1
Rectangle { x: 0; y: 42; width: 176; height: 14; color: "#d88c9a" }
Rectangle { x: 0; y: 56; width: 176; height: 26; color: "#14284b" }
Rectangle { x: 44; y: 26; width: 82; height: 44; color: "#1b1f3b"; border.color: "#f2d0a9"; border.width: 1 }
Rectangle { x: 44; y: 26; width: 82; height: 8; color: "#d88c9a" }
Rectangle { x: 0; y: 82; width: 176; height: 10; color: "#14172e" }
}
Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 } text: "🌅 DUSK PIXEL"; color: sel ? win.accentColor : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } text: "Закатный горизонт"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.applyTheme("dusk") }
}
}
// Выбор акцентного цвета
Rectangle {
width: 616; height: 52; color: win.bgCard; border.color: win.borderCol; border.width: 1
Text { x: 16; anchors.verticalCenter: parent.verticalCenter; text: "Акцентный цвет окна настроек"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Row {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
spacing: 10
Repeater {
model: ["#ff74c6", "#72ecff", "#b388ff", "#d88c9a", "#ff3b8d"]
delegate: Rectangle {
width: 24; height: 24; color: modelData
border.color: win.accentColor === modelData ? "#ffffff" : win.borderCol; border.width: win.accentColor === modelData ? 2 : 1
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.accentColor = modelData; win.playHover() } }
}
}
}
}
// Перезапуск живых обоев
Rectangle {
width: 616; height: 52; color: win.bgCard; border.color: win.borderCol; border.width: 1
Text { x: 16; anchors.verticalCenter: parent.verticalCenter; text: "Анимированные обои (windose-wallpaper)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 130; height: 28; color: win.bgSide; border.color: win.accentColor; border.width: 1
Text { anchors.centerIn: parent; text: "↻ Перезапустить"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
win.playHover()
Quickshell.execDetached(["sh", "-c", "pkill -9 -f '[w]indose-wallpaper/shell.qml' || true; setsid -f qs -p ~/.local/share/windose-wallpaper/shell.qml >/dev/null 2>&1"])
win.statusNote = "Живые обои перезапущены"
}
}
}
}
}
// ================= 2. ОКНА И HYPRLAND =================
Column {
visible: win.activeTab === "windows"
anchors.fill: parent; spacing: 14
Row {
spacing: 8
Text { text: "Окна и Hyprland"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Геометрия и поведение"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
// Скругление углов
Rectangle {
width: 616; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Скругление углов окон (Rounding)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "0 px — строгие пиксельные углы в стиле WINDOSE"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
spacing: 8
Repeater {
model: [0, 6, 12]
delegate: Rectangle {
readonly property bool act: win.curRounding === modelData
width: 58; height: 28; color: act ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
Text { anchors.centerIn: parent; text: modelData + " px"; color: act ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: act; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setRounding(modelData) }
}
}
}
}
// Отступы между окнами
Rectangle {
width: 616; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Отступы тайлинга (Gaps In / Out)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Расстояние между окнами и краями монитора"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
spacing: 8
Repeater {
model: [
{ gi: 3, go: 6, lbl: "Узкие" },
{ gi: 6, go: 12, lbl: "Средние" },
{ gi: 10, go: 20, lbl: "Широкие" }
]
delegate: Rectangle {
readonly property bool act: win.curGaps === modelData.lbl
width: 74; height: 28; color: act ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
Text { anchors.centerIn: parent; text: modelData.lbl; color: act ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: act; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setGaps(modelData.gi, modelData.go, modelData.lbl) }
}
}
}
}
// Режим игры (отключение hypridle)
Rectangle {
width: 616; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Автоблокировка при бездействии (hypridle)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Отключи на время долгих кат-сцен или игр на геймпаде"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 96; height: 28; color: win.idleActive ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
Text { anchors.centerIn: parent; text: win.idleActive ? "ВКЛЮЧЕНО" : "ВЫКЛ"; color: win.idleActive ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.toggleIdle() }
}
}
}
// ================= 3. КОМПАНЬОН И ЗВУК =================
Column {
visible: win.activeTab === "companion"
anchors.fill: parent; spacing: 14
Row {
spacing: 8
Text { text: "Компаньон и звук"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "JINE.EXE & 8-Bit Audio"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
// Тумблер 8-бит звуков
Rectangle {
width: 616; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Системные 8-бит звуки (SFX)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Щелчки меню, переключение столов и блипы голоса"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 96; height: 28; color: !win.sfxMuted ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
Text { anchors.centerIn: parent; text: !win.sfxMuted ? "ЗВУК ВКЛ" : "БЕЗ ЗВУКА"; color: !win.sfxMuted ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.toggleSfx() }
}
}
// Выбор звукового пака
                Rectangle {
                    width: 616; height: 64; color: win.bgCard; border.color: win.borderCol; border.width: 1
                    Column {
                        x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                        Text { text: "Звуковой пресет (Sound Pack)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                        Text { text: "Нажми, чтобы выбрать и прослушать звук"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
                    }
                    Row {
                        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                        spacing: 8

                        Rectangle {
                            readonly property bool act: win.curSfxPack === "classic"
                            width: 68; height: 28; color: act ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
                            Text { anchors.centerIn: parent; text: "8-Bit"; color: act ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: act; pixelSize: 10 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSfxPack("classic", "8-Bit") }
                        }
                        Rectangle {
                            readonly property bool act: win.curSfxPack === "soft"
                            width: 68; height: 28; color: act ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
                            Text { anchors.centerIn: parent; text: "Soft"; color: act ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: act; pixelSize: 10 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSfxPack("soft", "Soft") }
                        }
                        Rectangle {
                            readonly property bool act: win.curSfxPack === "wood"
                            width: 68; height: 28; color: act ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
                            Text { anchors.centerIn: parent; text: "Wood"; color: act ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: act; pixelSize: 10 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSfxPack("wood", "Wood") }
                        }
                    }
                }

                // Частота случайных реплик
Rectangle {
width: 616; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Болтливость KAngel (Таймер JINE.EXE)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Как часто она пишет тебе сама во время работы"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
spacing: 8
Repeater {
model: [
{ v: "off", l: "Тихо" },
{ v: "30m", l: "Редко" },
{ v: "10m", l: "Часто" }
]
delegate: Rectangle {
readonly property bool act: win.sayFreq === modelData.v
width: 66; height: 28; color: act ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
Text { anchors.centerIn: parent; text: modelData.l; color: act ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: act; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSayInterval(modelData.v, modelData.l) }
}
}
}
}
// Проверка реакций
Row {
spacing: 12
Repeater {
model: [
{ cmd: "idle", label: "💬 Тест: Фраза" },
{ cmd: "shot_wait", label: "💢 Тест: Ревность" },
{ cmd: "shot_good", label: "♡ Тест: Похвала" }
]
delegate: Rectangle {
width: 197; height: 38; color: win.bgCard; border.color: win.accentColor; border.width: 1
Text { anchors.centerIn: parent; text: modelData.label; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached([win.home + "/.local/bin/windose-say", modelData.cmd]) }
}
}
}
}
// ================= 4. СИСТЕМА И БЭКАП =================
Column {
visible: win.activeTab === "system"
anchors.fill: parent; spacing: 14
Text { text: "Система, обучение и Git-бэкап"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
// Интерактивный тур
Rectangle {
width: 616; height: 62; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 3
Text { text: "Интерактивный гид по нижнему бару (GUIDE.EXE)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Запускает знакомство с кнопками панели и дискетой"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 146; height: 30; color: win.accentColor
Text { anchors.centerIn: parent; text: "▶ Запустить тур"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
Quickshell.execDetached(["setsid", "-f", "qs", "-p", win.home + "/.local/share/windose-start/boot.qml"])
Qt.quit()
}
}
}
}
// Бэкап в windose-dots
Rectangle {
width: 616; height: 62; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column {
x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 3
Text { text: "Синхронизировать настройки с ~/windose-dots"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Сохраняет все текущие виджеты, темы и скрипты в репозиторий"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 146; height: 30; color: win.bgSide; border.color: win.accentColor; border.width: 1
Text { anchors.centerIn: parent; text: "💾 Сохранить всё"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
Quickshell.execDetached(["sh", "-c", "cp -r ~/.local/share/windose-* ~/.local/bin/windose-* ~/.config/hypr/settings/appearance.lua ~/windose-dots/.config/hypr/settings/ 2>/dev/null; cp -r ~/.local/share/windose-* ~/windose-dots/.local/share/ 2>/dev/null; cp ~/.local/bin/windose-* ~/windose-dots/.local/bin/ 2>/dev/null"])
win.statusNote = "Все файлы сохранены в ~/windose-dots!"
}
}
}
}
}
}
}
}
}
