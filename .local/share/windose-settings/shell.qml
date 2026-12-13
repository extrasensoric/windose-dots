import "../windose-i18n.js" as I18n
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

    property string uiLang: "ru"
    property string currentTheme: "dark"
    property string activeTab: "profile"
    property string userName: "ayanami"
    property string userBio: "WINDOSE Streamer"
    property int avatarRev: 1
    property string updCode: "OK"
    property string updTitle: "Проверка обновлений..."
    property string updCommit: ""
    property bool updBusy: false
    property bool isAdmin: false
    property bool adminBusy: false
    property string adminGitInfo: "main • v1.3"
    property string radarLine1: "📥 Клонов (14д): — (уник: —)  •  👁 Просмотров: — (уник: —)"
    property string radarLine2: "⭐ Звёзды: загрузка...  •  🍴 Форки: загрузка..."
    property bool widgetsOn: true
    property string maintScore: "100"
    property string maintFree: "—"
    property string maintFail: "0"
    property string maintJunk: "0"
    property string accentColor: "#ff74c6"
    property string statusNote: ""

    property int curRounding: 0
    property string curGaps: "Средние"
    property string curOpacity: "1.0"
    property bool blurEnabled: true
    property string curAnim: "Плавные"

    property string curScale: "1"
    property string curSens: "0.0"
    property string curKbOpt: "grp:alt_shift_toggle"

    property bool sfxMuted: false
    property string curSfxPack: "studio"
    property string sayFreq: "20m"
    property bool idleActive: true

    readonly property bool isLight: currentTheme === "light"
    readonly property color bgMain: isLight ? "#f8f0ff" : (currentTheme === "dusk" ? "#1b1f3b" : "#1e1230")
    readonly property color bgSide: isLight ? "#efe2fa" : (currentTheme === "dusk" ? "#2a2f57" : "#2e1c47")
    readonly property color bgCard: isLight ? "#ffffff" : (currentTheme === "dusk" ? "#25294a" : "#27183d")
    readonly property color borderCol: isLight ? "#7e57c2" : (currentTheme === "dusk" ? "#4b3b6b" : "#4a2a75")
    readonly property color textMain: isLight ? "#2b1252" : (currentTheme === "dusk" ? "#ffe6c7" : "#ffffff")
    readonly property color textSub: isLight ? "#6c489c" : (currentTheme === "dusk" ? "#d88c9a" : "#b388ff")

    Timer { id: avRefresh; interval: 1500; repeat: true; onTriggered: win.avatarRev += 1 }
        Process {
        id: checkUpdProc
        command: [win.home + "/.local/bin/windose-update", "check"]
        stdout: SplitParser {
            onRead: (d) => {
                let parts = d.trim().split("|")
                if (parts.length >= 2) {
                    win.updCode = parts[0]
                    win.updTitle = parts[1]
                    win.updCommit = parts[2] || ""
                }
            }
        }
    }

    Process {
        id: runUpdProc
        command: [win.home + "/.local/bin/windose-update", "run"]
        onExited: {
            win.updBusy = false
            win.statusNote = "WINDOSE обновлён ♡"
            checkUpdProc.running = true
        }
    }

        Process {
        id: adminCheckProc
        command: ["sh", "-c", "[ \"$USER\" = \"ayanami\" ] && [ -f ~/.config/overdose-dev-key ] && echo 1 || echo 0"]
        stdout: SplitParser { onRead: (d) => win.isAdmin = (d.trim() === "1") }
    }
    Process {
        id: adminActProc
        onExited: { win.adminBusy = false; win.statusNote = "Admin действие выполнено ♡"; checkUpdProc.running = true; adminCheckProc.running = true }
    }

        Process {
        id: wStateProc
        command: ["sh", "-c", "[ -f ~/.config/windose-hide-widgets ] && echo 0 || echo 1"]
        stdout: StdioCollector { onStreamFinished: win.widgetsOn = (text.trim() === "1") }
    }
    Process {
        id: maintCheckProc
        command: [win.home + "/.local/bin/windose-maint", "check"]
        stdout: StdioCollector {
            onStreamFinished: {
                let a = text.trim().split("|")
                if (a.length >= 4) { win.maintScore = a[0]; win.maintFree = a[1]; win.maintFail = a[2]; win.maintJunk = a[3] }
            }
        }
    }
    Process { id: maintCleanProc; onExited: { win.statusNote = "Система очищена ♡"; maintCheckProc.running = true } }

        Process {
        id: adminStatProc
        command: [win.home + "/.local/bin/windose-admin", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                let a = text.trim().split("|")
                if (a.length >= 4) win.adminGitInfo = "Ветка: " + a[0] + "  •  Коммит: " + a[1] + "  •  Тег: " + a[2] + "  •  Изменено: " + a[3]
            }
        }
    }
    Process {
        id: adminRadarProc
        command: [win.home + "/.local/bin/windose-admin", "radar"]
        stdout: StdioCollector {
            onStreamFinished: {
                let a = text.trim().split("|")
                if (a.length >= 6) {
                    win.radarLine1 = "📥 Клонов (14д): " + a[0] + " (уник: " + a[1] + ")   •   👁 Просмотров: " + a[2] + " (уник: " + a[3] + ")"
                    win.radarLine2 = "⭐ Звёзды: " + a[4] + "   •   🍴 Форки: " + a[5]
                }
            }
        }
    }

    onActiveTabChanged: { if (activeTab === "admin") { adminStatProc.running = true; adminRadarProc.running = true } }
    Process { id: langGetProc; command: [win.home + "/.local/bin/windose-lang", "get"]; stdout: StdioCollector { onStreamFinished: win.uiLang = text.trim() || "ru" } }
    Component.onCompleted: { langGetProc.running = true;  wStateProc.running = true; maintCheckProc.running = true;  readState.running = true; checkUpdProc.running = true; adminCheckProc.running = true }

    Process {
        id: readState
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark; echo '---'; [ -f ~/.config/windose-mute ] && echo 1 || echo 0; echo '---'; pgrep -x hypridle >/dev/null && echo 1 || echo 0; echo '---'; [ -f ~/.config/windose-sfx-pack ] && cat ~/.config/windose-sfx-pack || echo studio; echo '---'; [ -f ~/.config/windose-profile/name ] && cat ~/.config/windose-profile/name || echo $USER; echo '---'; [ -f ~/.config/windose-profile/bio ] && cat ~/.config/windose-profile/bio || echo WINDOSE Streamer"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.split("---")
                win.currentTheme = (p[0] || "dark").trim()
                win.sfxMuted = ((p[1] || "0").trim() === "1")
                win.idleActive = ((p[2] || "1").trim() === "1")
                win.curSfxPack = (p[3] || "studio").trim()
                win.userName = (p[4] || "ayanami").trim()
                win.userBio = (p[5] || "WINDOSE Streamer").trim()
                win.userName = (p[4] || "ayanami").trim()
                win.userBio = (p[5] || "WINDOSE Streamer").trim()
                Quickshell.execDetached([win.home + "/.local/bin/windose-sfx", "open"])
            }
        }
    }

    function playClick() {
        Quickshell.execDetached([home + "/.local/bin/windose-sfx", "click"])
    }

    function applyTheme(t) {
        currentTheme = t
        Quickshell.execDetached([home + "/.local/bin/windose-theme", t])
        statusNote = "Тема: " + t.toUpperCase()
    }

    function setRounding(r) {
        curRounding = r; playClick()
        Quickshell.execDetached([home + "/.local/bin/windose-ctl", "rounding", String(r)])
        statusNote = "Скругление: " + r + "px"
    }

    function setGaps(gi, go, label) {
        curGaps = label; playClick()
        Quickshell.execDetached([home + "/.local/bin/windose-ctl", "gaps", String(gi), String(go)])
        statusNote = "Отступы: " + label
    }

    function setOpacity(val, label) {
        curOpacity = val; playClick()
        Quickshell.execDetached([home + "/.local/bin/windose-ctl", "opacity", val])
        statusNote = "Прозрачность окон: " + label
    }

    function toggleBlur() {
        blurEnabled = !blurEnabled; playClick()
        Quickshell.execDetached([home + "/.local/bin/windose-ctl", "blur", blurEnabled ? "1" : "0"])
        statusNote = "Размытие фона: " + (blurEnabled ? "ВКЛ" : "ВЫКЛ")
    }

    function setAnimSpeed(mult, label) {
        curAnim = label; playClick()
        Quickshell.execDetached(["hyprctl", "keyword", "animations:enabled", mult === "0" ? "false" : "true"])
        statusNote = "Анимации: " + label
    }

    function setScale(sc) {
        curScale = sc; playClick()
        Quickshell.execDetached([home + "/.local/bin/windose-ctl", "scale", sc])
        statusNote = "Масштаб экрана: " + sc + "x"
    }

    function setSens(val, label) {
        curSens = val; playClick()
        Quickshell.execDetached([home + "/.local/bin/windose-ctl", "sens", val])
        statusNote = "Мышь: " + label
    }

    function setKbOpt(opt, label) {
        curKbOpt = opt; playClick()
        Quickshell.execDetached([home + "/.local/bin/windose-ctl", "kb", opt])
        statusNote = "Смена языка: " + label
    }

    function setSfxPack(pk, label) {
        curSfxPack = pk; sfxMuted = false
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
            Quickshell.execDetached([home + "/.local/bin/windose-sfx", "open"])
            statusNote = "Звуки интерфейса: ВКЛ"
        }
    }

    function setSayInterval(val, label) {
        sayFreq = val; playClick()
        if (val === "off") {
            Quickshell.execDetached(["systemctl", "--user", "stop", "windose-say.timer"])
            statusNote = "Реплики KAngel: выключены"
        } else {
            Quickshell.execDetached(["sh", "-c", "sed -i 's/OnUnitActiveSec=.*/OnUnitActiveSec=" + val + "/' ~/.config/systemd/user/windose-say.timer && systemctl --user daemon-reload && systemctl --user restart windose-say.timer"])
            statusNote = "Интервал фраз: " + label
        }
    }

    function toggleIdle() {
        idleActive = !idleActive; playClick()
        if (idleActive) {
            Quickshell.execDetached(["setsid", "-f", "hypridle"])
            statusNote = "Автоблокировка АФК: ВКЛ"
        } else {
            Quickshell.execDetached(["pkill", "-x", "hypridle"])
            statusNote = "Автоблокировка АФК: ВЫКЛ (игровой режим)"
        }
    }

    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }

    Rectangle { anchors.fill: parent; color: "#0c0417"; opacity: 0.45 }
    MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

    // Главное окно WINDOSE OS - Настройки (900x600)
    Item {
        width: 900; height: 600
        anchors.centerIn: parent

        Rectangle { x: 8; y: 8; width: 900; height: 600; color: "#0c0417"; opacity: 0.7 }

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
                    Text { text: "over // DOSE v2.0 K-Yo!(Beta) — Центр управления"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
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
                            source: "file://" + win.home + "/.config/windose-profile/avatar.png?r=" + win.avatarRev
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: win.userName; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 } }
Text { text: win.userBio; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
}
}
Column {
x: 10; y: 78; width: 206; spacing: 4
// 5 вкладок настроек
                    Rectangle {
                        visible: win.isAdmin
                        readonly property bool sel: win.activeTab === "admin"
                        width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#ffe0a3" : "#3d2218") : "transparent"; border.color: Boolean(parent && parent.sel) ? "#ffb84d" : "#6b4423"; border.width: 1
                        Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: "#ffb84d"; Behavior on y { NumberAnimation { duration: 160 } } Behavior on height { NumberAnimation { duration: 160 } } }
                        Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
                            Text { text: "👑"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                            Text { text: "DEV // ADMIN"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "admin"; win.statusNote = "Режим создателя (ayanami) ♡" } }
                    }

                    Rectangle {
                        readonly property bool sel: win.activeTab === "maint"
                        width: 206; height: 36; color: Boolean(parent && parent.sel) ? win.bgCard : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
                        Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160 } } Behavior on height { NumberAnimation { duration: 160 } } }
                        Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
                            Text { text: "❖"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                            Text { text: I18n.t(win.uiLang, "tab_maint", "Обслуживание"); color: win.activeTab === "maint" ? win.accentColor : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: win.activeTab === "maint"; pixelSize: 11 } }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "maint"; maintCheckProc.running = true } }
                    }

                    Rectangle {
                        readonly property bool sel: win.activeTab === "updates"
                        width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#e2ccf7" : "#321f4d") : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
                        Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
                        Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
                            Text { text: "🔄"; color: Boolean(parent && parent.sel) ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                            Text { text: I18n.t(win.uiLang, "tab_upd", "Обновления"); color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.sel); pixelSize: 11 } }
                        }
                        Rectangle {
                            visible: win.updCode === "NEW"
                            anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            width: 18; height: 18; color: win.accentColor
                            Text { anchors.centerIn: parent; text: "!"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "updates"; win.statusNote = ""; checkUpdProc.running = true; adminCheckProc.running = true } }
                    }

                    Rectangle {
                        readonly property bool sel: win.activeTab === "profile"
                        width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#e2ccf7" : "#321f4d") : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
                        Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
                        Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
                            Text { text: "👤"; color: Boolean(parent && parent.sel) ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                            Text { text: I18n.t(win.uiLang, "tab_prof", "Профиль"); color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.sel); pixelSize: 11 } }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "profile"; win.statusNote = "" } }
                    }

Rectangle {
readonly property bool sel: win.activeTab === "personalization"
width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#e2ccf7" : "#321f4d") : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
Text { text: "🎨"; color: Boolean(parent && parent.sel) ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
Text { text: I18n.t(win.uiLang, "tab_pers", "Персонализация"); color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.sel); pixelSize: 11 } }
}
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "personalization"; win.statusNote = "" } }
}
Rectangle {
readonly property bool sel: win.activeTab === "windows"
width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#e2ccf7" : "#321f4d") : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
Text { text: "🪟"; color: Boolean(parent && parent.sel) ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
Text { text: I18n.t(win.uiLang, "tab_win", "Окна и эффекты"); color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.sel); pixelSize: 11 } }
}
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "windows"; win.statusNote = "" } }
}
Rectangle {
readonly property bool sel: win.activeTab === "display"
width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#e2ccf7" : "#321f4d") : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
Text { text: "🖥"; color: Boolean(parent && parent.sel) ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
Text { text: I18n.t(win.uiLang, "tab_disp", "Экран и ввод"); color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.sel); pixelSize: 11 } }
}
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "display"; win.statusNote = "" } }
}
Rectangle {
readonly property bool sel: win.activeTab === "companion"
width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#e2ccf7" : "#321f4d") : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
Text { text: "💬"; color: Boolean(parent && parent.sel) ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
Text { text: I18n.t(win.uiLang, "tab_snd", "Компаньон и звук"); color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.sel); pixelSize: 11 } }
}
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "companion"; win.statusNote = "" } }
}
Rectangle {
readonly property bool sel: win.activeTab === "system"
width: 206; height: 36; color: Boolean(parent && parent.sel) ? (win.isLight ? "#e2ccf7" : "#321f4d") : "transparent"; border.color: Boolean(parent && parent.sel) ? win.accentColor : "transparent"; border.width: 1
Rectangle { x: 2; y: Boolean(parent && parent.sel) ? 6 : 18; width: 3; height: Boolean(parent && parent.sel) ? 24 : 0; color: win.accentColor; Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
Row { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
Text { text: "⚙"; color: Boolean(parent && parent.sel) ? win.accentColor : win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
Text { text: I18n.t(win.uiLang, "tab_sys", "Система и бэкап"); color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.sel); pixelSize: 11 } }
}
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.activeTab = "system"; win.statusNote = "" } }
}
}
Text {
x: 16; anchors { bottom: parent.bottom; bottomMargin: 14 }
width: 194; wrapMode: Text.WordWrap
text: win.statusNote || "over // DOSE v2.0 K-Yo!(Beta)\n[ESC] — закрыть"
color: win.statusNote ? win.accentColor : win.textSub
font { family: "JetBrainsMono Nerd Font"; bold: win.statusNote !== ""; pixelSize: 10 }
}
Rectangle { anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: 1; color: win.borderCol }
}
// Правая область контента
Item {
x: 246; y: 46; width: parent.width - 264; height: parent.height - 62
// ================= 1. ПЕРСОНАЛИЗАЦИЯ =================
                // ================= 0. ПРОФИЛЬ =================
                // ================= ОБНОВЛЕНИЯ =================
                Column {
                    visible: win.activeTab === "admin" && win.isAdmin
                    opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
                    anchors.fill: parent; spacing: 8

                    Item {
                        width: 634; height: 20
                        Text { text: "👑 DEV // ADMIN (ayanami)"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 14 } }
                        Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: win.adminGitInfo; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
                    }

                    // 1. Деплой на GitHub
                    Rectangle {
                        width: 634; height: 60; color: win.bgCard; border.color: "#ffb84d"; border.width: 1
                        Column {
                            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter } spacing: 2
                            Text { text: "🚀 Деплой всех локальных правок на GitHub"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                            Text { width: 420; wrapMode: Text.WordWrap; text: "Синхронизирует скрипты, QML, шрифты и конфиги в ~/overdose-os и сделает git push"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
                        }
                        Rectangle {
                            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            width: 166; height: 32; color: win.adminBusy ? win.bgSide : "#ffb84d"; border.color: "#ffffff"; border.width: 1
                            Text { anchors.centerIn: parent; text: win.adminBusy ? "⏳ ПУШИМ..." : "🚀 PUSH В GITHUB"; color: "#1c0e04"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                            MouseArea {
                                anchors.fill: parent; enabled: !win.adminBusy; cursorShape: Qt.PointingHandCursor
                                onClicked: { win.playClick(); win.adminBusy = true; adminActProc.command = [win.home + "/.local/bin/windose-admin", "push"]; adminActProc.running = true }
                            }
                        }
                    }

                    // 2. Выпуск нового релиза + авто-GitHub Release
                    Rectangle {
                        width: 634; height: 46; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Text { x: 12
                                anchors.verticalCenter: parent.verticalCenter; text: "🏷 Выпустить релиз (тег + GitHub Release):"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                        Row {
                            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } spacing: 8
                            Rectangle {
                                width: 92; height: 26; color: win.bgSide; border.color: "#ffb84d"; border.width: 1
                                TextInput { id: verInp; anchors { fill: parent; margins: 5 } text: "v2.0-K-Yo-Beta"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                            }
                            Rectangle {
                                width: 132; height: 26; color: "#ffb84d"
                                Text { anchors.centerIn: parent; text: "Опубликовать"; color: "#1c0e04"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                                MouseArea {
                                    anchors.fill: parent; enabled: !win.adminBusy; cursorShape: Qt.PointingHandCursor
                                    onClicked: { win.playClick(); win.adminBusy = true; adminActProc.command = [win.home + "/.local/bin/windose-admin", "release", verInp.text]; adminActProc.running = true }
                                }
                            }
                        }
                    }

                    // 3. Быстрый рестарт модулей
                    Rectangle {
                        width: 634; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Column {
                            anchors { fill: parent; margins: 8 } spacing: 5
                            Text { text: "⚡ Быстрый рестарт живых модулей:"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                            Row {
                                spacing: 8
                                Rectangle { width: 147; height: 24; color: win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "🔄 Нижний бар"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "restart", "bar"]) } } }
                                Rectangle { width: 147; height: 24; color: win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "🖼 Живые обои"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "restart", "wall"]) } } }
                                Rectangle { width: 147; height: 24; color: win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "🎀 JINE.EXE"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "restart", "jine"]) } } }
                                Rectangle { width: 147; height: 24; color: win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "📊 Виджеты"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "restart", "widgets"]) } } }
                            }
                        }
                    }

                    // 4. Инструменты разработчика + Читы KAngel
                    Rectangle {
                        width: 634; height: 86; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Column {
                            anchors { fill: parent; margins: 8 } spacing: 6
                            Text { text: "🛠 Инструменты разработчика и отладка KAngel:"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                            Row {
                                spacing: 8
                                Rectangle { width: 199; height: 24; color: win.bgSide; border.color: "#ffb84d"; border.width: 1; Text { anchors.centerIn: parent; text: "📁 Открыть ~/overdose-os"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "open-repo"]) } } }
Rectangle { width: 199; height: 24; color: win.bgSide; border.color: "#ffb84d"; border.width: 1; Text { anchors.centerIn: parent; text: "📜 Живые логи QML"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "logs"]) } } }
Rectangle { width: 199; height: 24; color: win.bgSide; border.color: "#ff5c8a"; border.width: 1; Text { anchors.centerIn: parent; text: "⏪ Откат коммита (Undo)"; color: "#ff5c8a"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "undo"]); adminStatProc.running = true } } }
}
Row {
spacing: 8
Rectangle { width: 303; height: 24; color: win.bgSide; border.color: win.accentColor; border.width: 1; Text { anchors.centerIn: parent; text: "💖 KAngel Чит: MAX Статы (100/0/100)"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "pet-debug", "max"]) } } }
Rectangle { width: 303; height: 24; color: win.bgSide; border.color: "#ff5c8a"; border.width: 1; Text { anchors.centerIn: parent; text: "⚡ KAngel Чит: Тест перегруза (TSUN)"; color: "#ff5c8a"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-admin", "pet-debug", "tsun"]) } } }
}
}
}
// 5. Радар скачиваний и фанатов репозитория
Rectangle {
width: 634; height: 64; color: win.bgCard; border.color: "#72ecff"; border.width: 1
Column {
anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter } spacing: 3
Text { text: "📡 Радар репозитория (кто скачал и оценил windose-dots):"; color: "#72ecff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
Text { text: win.radarLine1; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
Text { width: 520; elide: Text.ElideRight; text: win.radarLine2; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
width: 82; height: 26; color: win.bgSide; border.color: "#72ecff"; border.width: 1
Text { anchors.centerIn: parent; text: "🔄 Обновить"; color: "#72ecff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); adminRadarProc.running = true } }
}
}
}
                Column {
                    visible: win.activeTab === "maint"
                    opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
                    anchors.fill: parent; spacing: 12

                    Text { text: "Система > Обслуживание и здоровье over // DOSE"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 16 } }

                    Rectangle {
                        width: 634; height: 94; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Row {
                            anchors { fill: parent; margins: 16 } spacing: 20
                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                Text { text: win.maintScore; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 34 } }
                                Text { text: "из 100 баллов"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
                            }
                            Column {
                                anchors.verticalCenter: parent.verticalCenter; spacing: 5
                                Text { text: "✔ Свободно на системном диске: " + win.maintFree + " ГБ"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                                Text { text: (win.maintFail === "0" ? "✔ Все системные службы работают штатно" : "⚠ Ошибок в службах systemd: " + win.maintFail); color: win.maintFail === "0" ? win.textMain : "#ff5c8a"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                                Text { text: "🗑 Можно освободить кэша: " + win.maintJunk + " МБ"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                            }
                        }
                    }

                    Row {
                        spacing: 12
                        Rectangle {
                            width: 240; height: 42; color: win.accentColor; border.color: "#ffffff"; border.width: 1
                            Text { anchors.centerIn: parent; text: "🧹 Очистить кэш (" + win.maintJunk + " МБ)"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); maintCleanProc.command = [win.home + "/.local/bin/windose-maint", "clean"]; maintCleanProc.running = true } }
                        }
                        Rectangle {
                            width: 170; height: 42; color: win.bgCard; border.color: win.borderCol; border.width: 1
                            Text { anchors.centerIn: parent; text: "🔍 Проверить снова"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); maintCheckProc.running = true } }
                        }
                    }
                }

                Column {
                    visible: win.activeTab === "updates"; opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
                    anchors.fill: parent; spacing: 14
                    Text { text: "Система > Центр обновлений over // DOSE 1.0"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }

                    Rectangle {
                        width: 634; height: 116; color: win.bgCard; border.color: win.updCode === "NEW" ? win.accentColor : win.borderCol; border.width: 2
                        Row {
                            anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter } spacing: 16
                            Rectangle {
                                width: 64; height: 64; color: win.bgSide; border.color: win.accentColor; border.width: 2
                                Text { anchors.centerIn: parent; text: win.updCode === "NEW" ? "✨" : (win.updCode === "DIRTY" ? "🛠" : "♡"); color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 26 } }
                            }
                            Column {
                                anchors.verticalCenter: parent.verticalCenter; spacing: 6
                                Text { text: win.updTitle; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 } }
                                Text { text: "Последний патч: " + win.updCommit; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } width: 490; elide: Text.ElideRight }
                                Text { text: win.updCode === "NEW" ? "Нажми пиксельную кнопку ниже для обновления" : "Синхронизировано с ~/overdose-os"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                            }
                        }
                    }

                    Row {
                        spacing: 12
                        Rectangle {
                            id: updBtn; width: 310; height: 48; clip: true; scale: updMa.pressed ? 0.96 : (updMa.containsMouse ? 1.02 : 1.0); Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } } color: win.updBusy ? win.bgSide : win.accentColor; border.color: win.isLight ? "#36124d" : "#ffffff"; border.width: 2
                            Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#ffffff"; opacity: 0.85 }
                            Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#ffffff"; opacity: 0.85 }
                            Text { anchors.centerIn: parent; text: win.updBusy ? "⏳ ОБНОВЛЯЕМ..." : "💖 ОБНОВИТЬ over // DOSE ♡"; color: win.updBusy ? win.textMain : "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 } }
                            MouseArea { id: updMa; anchors.fill: parent; hoverEnabled: true; enabled: !win.updBusy; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); win.updBusy = true; win.statusNote = "Обновление..."; runUpdProc.running = true } }
                        }
                        Rectangle {
                            width: 195; height: 48; clip: true; color: win.bgCard; border.color: win.borderCol; border.width: 2
                            Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#ffffff"; opacity: 0.35 }
                            Text { anchors.centerIn: parent; text: "🔍 Проверить снова"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); win.updTitle = "Проверяем..."; checkUpdProc.running = true; adminCheckProc.running = true } }
                        }
                    }
                }

                Column {
                    visible: win.activeTab === "profile"; opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
                    anchors.fill: parent; spacing: 12

                    Row {
                        spacing: 8
                        Text { text: I18n.t(win.uiLang, "tab_prof", "Профиль"); color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
                        Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
                        Text { text: "Аватар и учётная запись"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
                    }

                    // Карточка выбора аватарки
                    Rectangle {
                        width: 634; height: 112; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Rectangle {
                            x: 16; y: 14; width: 84; height: 84; color: win.bgSide; border.color: win.accentColor; border.width: 2; clip: true
                            Image { anchors.fill: parent; anchors.margins: 2; fillMode: Image.PreserveAspectCrop; source: "file://" + win.home + "/.config/windose-profile/avatar.png?r=" + win.avatarRev }
                        }
                        Column {
                            x: 116; y: 16; spacing: 8
                            Text { text: "Выбери аватарку (для настроек и экрана входа)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                            Row {
                                spacing: 8
                                Rectangle { width: 110; height: 30; color: win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "♡ KAngel"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-profile-apply", "avatar", win.home + "/.local/share/windose-jine/calm.png"]); win.avatarRev += 1; win.statusNote = "Аватар: KAngel" } } }
                                Rectangle { width: 170; height: 30; color: win.accentColor; Text { anchors.centerIn: parent; text: "📂 Выбрать файл..."; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-profile-apply", "pick"]); avRefresh.restart(); win.statusNote = "Выбор файла..." } } }
                            }
                            Text { text: "Откроется проводник выбора картинки (обрежется в квадрат 256×256)"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
                        }
                    }

                    // Изменение никнейма
                    Rectangle {
                        width: 634; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Text { x: 16
                                anchors.verticalCenter: parent.verticalCenter; text: "Отображаемый никнейм"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                        Row {
                            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
                            Rectangle { width: 170; height: 30; color: win.bgSide; border.color: win.accentColor; border.width: 1; TextInput { id: nameInp; anchors { fill: parent; margins: 7 } text: win.userName; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } } }
                            Rectangle { width: 88; height: 30; color: win.accentColor; Text { anchors.centerIn: parent; text: "Сохранить"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.userName = nameInp.text; win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-profile-apply", "name", nameInp.text]); win.statusNote = "Ник сохранён!" } } }
                        }
                    }

                    // Подпись под ником
                    Rectangle {
                        width: 634; height: 58; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Text { x: 16
                                anchors.verticalCenter: parent.verticalCenter; text: "Подпись под ником"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                        Row {
                            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
                            Rectangle { width: 170; height: 30; color: win.bgSide; border.color: win.borderCol; border.width: 1; TextInput { id: bioInp; anchors { fill: parent; margins: 7 } text: win.userBio; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 } } }
                            Rectangle { width: 88; height: 30; color: win.bgSide; border.color: win.accentColor; border.width: 1; Text { anchors.centerIn: parent; text: "Применить"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.userBio = bioInp.text; win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-profile-apply", "bio", bioInp.text]); win.statusNote = "Подпись сохранена!" } } }
                        }
                    }
                }

Flickable {
visible: win.activeTab === "personalization"; opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
anchors.fill: parent
contentWidth: width
contentHeight: persCol.implicitHeight + 16
clip: true
Column {
id: persCol
width: parent.width; spacing: 14
Row {
spacing: 8
Text { text: I18n.t(win.uiLang, "tab_pers", "Персонализация"); color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Цвета и темы"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
                    Rectangle {
                        width: 634; height: 50; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Row {
                            anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
                            Text {
                                text: "🌐 Язык / Language:"
                                color: win.textMain
                                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Rectangle {
                                width: 118; height: 26; color: win.uiLang === "ru" ? win.accentColor : win.bgSide; border.color: win.accentColor; border.width: 1
                                Text { anchors.centerIn: parent; text: "🇷🇺 Русский"; color: win.uiLang === "ru" ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); win.uiLang = "ru"; Quickshell.execDetached([win.home + "/.local/bin/windose-lang", "set", "ru"]) } }
                            }
                            Rectangle {
                                width: 118; height: 26; color: win.uiLang === "en" ? win.accentColor : win.bgSide; border.color: win.accentColor; border.width: 1
                                Text { anchors.centerIn: parent; text: "🇺🇸 English"; color: win.uiLang === "en" ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); win.uiLang = "en"; Quickshell.execDetached([win.home + "/.local/bin/windose-lang", "set", "en"]) } }
                            }
                        }
                    }

                    Rectangle {
                        width: 634; height: 50; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Row {
                            anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
                            Text { text: "🌐 Язык интерфейса / Language:"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                                anchors.verticalCenter: parent.verticalCenter }
                            Rectangle {
                                width: 118; height: 26; color: win.uiLang === "ru" ? win.accentColor : win.bgSide; border.color: win.accentColor; border.width: 1
                                Text { anchors.centerIn: parent; text: "🇷🇺 Русский"; color: win.uiLang === "ru" ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); win.uiLang = "ru"; Quickshell.execDetached([win.home + "/.local/bin/windose-lang", "set", "ru"]) } }
                            }
                            Rectangle {
                                width: 118; height: 26; color: win.uiLang === "en" ? win.accentColor : win.bgSide; border.color: win.accentColor; border.width: 1
                                Text { anchors.centerIn: parent; text: "🇺🇸 English"; color: win.uiLang === "en" ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); win.uiLang = "en"; Quickshell.execDetached([win.home + "/.local/bin/windose-lang", "set", "en"]) } }
                            }
                        }
                    }

Row {
spacing: 14
// KANGEL DAY
Rectangle {
readonly property bool sel: win.currentTheme === "light"
width: 202; height: 146; color: win.bgCard
border.color: Boolean(parent && parent.sel) ? win.accentColor : win.borderCol; border.width: Boolean(parent && parent.sel) ? 2 : 1
Rectangle {
x: 10; y: 10; width: 182; height: 92; color: "#d9ecff"; border.color: "#b388ff"; border.width: 1
Rectangle { x: 24; y: 18; width: 46; height: 16; radius: 8; color: "#ffffff" }
Rectangle { x: 112; y: 28; width: 52; height: 18; radius: 9; color: "#ffffff" }
Rectangle { x: 50; y: 34; width: 78; height: 42; color: "#f8f0ff"; border.color: "#ff74c6"; border.width: 1 }
Rectangle { x: 50; y: 34; width: 78; height: 8; color: "#ff74c6" }
Rectangle { x: 0; y: 82; width: 182; height: 10; color: "#e8d7f5" }
}
Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 } text: "☀ KANGEL DAY"; color: Boolean(parent && parent.sel) ? win.accentColor : (win.isLight ? "#2b1252" : "#ffffff"); font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } text: "Пастель и облака"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.applyTheme("light") }
}
// AME NIGHT
Rectangle {
readonly property bool sel: win.currentTheme === "dark"
width: 202; height: 146; color: win.bgCard
border.color: Boolean(parent && parent.sel) ? win.accentColor : win.borderCol; border.width: Boolean(parent && parent.sel) ? 2 : 1
Rectangle {
x: 10; y: 10; width: 182; height: 92; color: "#140824"; border.color: "#4a2a75"; border.width: 1
Rectangle { x: 140; y: 14; width: 20; height: 20; radius: 10; color: "#fff0fc" }
Rectangle { x: 147; y: 12; width: 18; height: 18; radius: 9; color: "#140824" }
Rectangle { x: 40; y: 30; width: 84; height: 46; color: "#24163b"; border.color: "#ff74c6"; border.width: 1 }
Rectangle { x: 40; y: 30; width: 84; height: 8; color: "#ff74c6" }
Rectangle { x: 0; y: 82; width: 182; height: 10; color: "#180e29" }
}
Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 } text: "☾ AME NIGHT"; color: Boolean(parent && parent.sel) ? win.accentColor : (win.isLight ? "#2b1252" : "#ffffff"); font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } text: "Неон, луна и звёзды"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.applyTheme("dark") }
}
// DUSK PIXEL
Rectangle {
readonly property bool sel: win.currentTheme === "dusk"
width: 202; height: 146; color: win.bgCard
border.color: Boolean(parent && parent.sel) ? win.accentColor : win.borderCol; border.width: Boolean(parent && parent.sel) ? 2 : 1
Rectangle {
x: 10; y: 10; width: 182; height: 92; color: "#1b1f3b"; border.color: "#4b3b6b"; border.width: 1
Rectangle { x: 0; y: 42; width: 182; height: 14; color: "#d88c9a" }
Rectangle { x: 0; y: 56; width: 182; height: 26; color: "#14284b" }
Rectangle { x: 46; y: 26; width: 82; height: 44; color: "#1b1f3b"; border.color: "#f2d0a9"; border.width: 1 }
Rectangle { x: 46; y: 26; width: 82; height: 8; color: "#d88c9a" }
Rectangle { x: 0; y: 82; width: 182; height: 10; color: "#14172e" }
}
Text { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 108 } text: "🌅 DUSK PIXEL"; color: Boolean(parent && parent.sel) ? win.accentColor : (win.isLight ? "#2b1252" : "#ffffff"); font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 } text: "Закатный горизонт"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.applyTheme("dusk") }
}
}
// Акцентный цвет
Rectangle {
width: 634; height: 52; color: win.bgCard; border.color: win.borderCol; border.width: 1
Text { x: 16
                                anchors.verticalCenter: parent.verticalCenter; text: "Акцентный цвет окна настроек"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Row {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
spacing: 10
Rectangle { width: 24; height: 24; color: "#ff74c6"; border.color: win.accentColor === "#ff74c6" ? "#ffffff" : win.borderCol; border.width: 2; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.accentColor = "#ff74c6"; win.playClick() } } }
Rectangle { width: 24; height: 24; color: "#72ecff"; border.color: win.accentColor === "#72ecff" ? "#ffffff" : win.borderCol; border.width: 2; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.accentColor = "#72ecff"; win.playClick() } } }
Rectangle { width: 24; height: 24; color: "#b388ff"; border.color: win.accentColor === "#b388ff" ? "#ffffff" : win.borderCol; border.width: 2; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.accentColor = "#b388ff"; win.playClick() } } }
Rectangle { width: 24; height: 24; color: "#d88c9a"; border.color: win.accentColor === "#d88c9a" ? "#ffffff" : win.borderCol; border.width: 2; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.accentColor = "#d88c9a"; win.playClick() } } }
Rectangle { width: 24; height: 24; color: "#ff3b8d"; border.color: win.accentColor === "#ff3b8d" ? "#ffffff" : win.borderCol; border.width: 2; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.accentColor = "#ff3b8d"; win.playClick() } } }
}
}
// Перезапуск живых обоев
Rectangle {
width: 634; height: 52; color: win.bgCard; border.color: win.borderCol; border.width: 1
Text { x: 16
                                anchors.verticalCenter: parent.verticalCenter; text: "Анимированные обои (windose-wallpaper)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 136; height: 28; color: win.bgSide; border.color: win.accentColor; border.width: 1
Text { anchors.centerIn: parent; text: "↻ Перезапустить"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
win.playClick()
Quickshell.execDetached(["sh", "-c", "pkill -9 -f '[w]indose-wallpaper/shell.qml' || true; setsid -f qs -p ~/.local/share/windose-wallpaper/shell.qml >/dev/null 2>&1"])
win.statusNote = "Живые обои перезапущены"
}
}
}
}

                    
                    Rectangle {
                        width: 634; height: 54; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Column {
                            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter } spacing: 2
                            Text { text: "📊 Виджеты рабочего стола (clock / player / vitals / disks)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                            Text { text: "Отображать 8-битные виджеты в левом углу рабочего стола"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                        }
                        Rectangle {
                            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                            width: 96; height: 28
                            color: win.widgetsOn ? win.accentColor : win.bgSide
                            border.color: win.borderCol; border.width: 1
                            Text { anchors.centerIn: parent; text: win.widgetsOn ? "ВКЛ ♡" : "ВЫКЛ"; color: win.widgetsOn ? "#140824" : win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    win.playClick()
                                    win.widgetsOn = !win.widgetsOn
                                    Quickshell.execDetached(["sh", "-c", win.widgetsOn ? "rm -f ~/.config/windose-hide-widgets" : "touch ~/.config/windose-hide-widgets"])
                                    win.statusNote = win.widgetsOn ? "Виджеты включены ♡" : "Виджеты скрыты"
                                }
                            }
                        }
                    }

Rectangle {
                        width: 634; height: 222; color: win.bgCard; border.color: win.borderCol; border.width: 1
                        Column {
                            anchors { fill: parent; margins: 14 }
                            spacing: 10
                            Row {
                                width: parent.width
                                Text { text: "🖼 Обои рабочего стола"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } width: 430 }
                                Rectangle {
                                    width: 174; height: 26; color: win.accentColor; border.color: win.borderCol; border.width: 1
                                    Text { anchors.centerIn: parent; text: "📂 Свои обои..."; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.playClick(); Quickshell.execDetached([win.home + "/.local/bin/windose-wall-apply", "pick"]); win.statusNote = "Выбор обоев..." } }
                                }
                            }
                            Grid {
                                columns: 3; spacing: 10
                                Repeater {
                                    model: [
                                        { file: "01_kangel_day.png", title: "♡ KAngel Hearts" },
                                        { file: "02_angel_cloud.png", title: "☁ Angel Cloud" },
                                        { file: "03_ame_night.png", title: "☾ Ame Night Grid" },
                                        { file: "04_overdose_neon.png", title: "💖 Overdose Neon" },
                                        { file: "05_dusk_synth.png", title: "🌅 Dusk Horizon" },
                                        { file: "06_cyber_stream.png", title: "⚡ Cyber Stream" }
                                    ]
                                    Rectangle {
                                        width: 196; height: 76; color: win.bgSide; border.color: win.accentColor; border.width: 1; clip: true
                                        Image { anchors.fill: parent; anchors.margins: 2; fillMode: Image.PreserveAspectCrop; source: "file://" + win.home + "/.local/share/windose-wallpaper/walls/" + modelData.file }
                                        Rectangle { anchors.fill: parent; anchors.margins: 2; color: win.isLight ? "#55ffcce8" : (win.theme === "dusk" ? "#44ff88b8" : "#441a0836") }
                                        Rectangle { anchors.fill: parent; anchors.margins: 2; color: win.isLight ? "#55ffcce8" : (win.theme === "dusk" ? "#44ff88b8" : "#441a0836") }
                                        Rectangle {
                                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                                            height: 20; color: "#cc180b2b"
                                            Text { anchors.centerIn: parent; text: modelData.title; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
                                        }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                win.playClick()
                                                Quickshell.execDetached([win.home + "/.local/bin/windose-wall-apply", "set", win.home + "/.local/share/windose-wallpaper/walls/" + modelData.file])
                                                win.statusNote = "Обои: " + modelData.title
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
}
// ================= 2. ОКНА И ЭФФЕКТЫ =================
}

Column {
visible: win.activeTab === "windows"; opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
anchors.fill: parent; spacing: 12
Row {
spacing: 8
Text { text: I18n.t(win.uiLang, "tab_win", "Окна и эффекты"); color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Hyprland Compositor"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
// Скругление
Rectangle {
width: 634; height: 54; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Скругление углов окон (Rounding)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "0 px — строгие пиксельные рамки"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.curRounding === 0; width: 60; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "0 px"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setRounding(0) } }
Rectangle { readonly property bool act: win.curRounding === 6; width: 60; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "6 px"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setRounding(6) } }
Rectangle { readonly property bool act: win.curRounding === 12; width: 60; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "12 px"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setRounding(12) } }
}
}
// Отступы
Rectangle {
width: 634; height: 54; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Отступы тайлинга (Gaps In / Out)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Плотность расположения окон на экране"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.curGaps === "Узкие"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Узкие"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setGaps(3, 6, "Узкие") } }
Rectangle { readonly property bool act: win.curGaps === "Средние"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Средние"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setGaps(6, 12, "Средние") } }
Rectangle { readonly property bool act: win.curGaps === "Широкие"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Широкие"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setGaps(10, 20, "Широкие") } }
}
}
// Прозрачность
Rectangle {
width: 634; height: 54; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Прозрачность окон (Window Opacity)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Эффект полупрозрачного стекла для терминалов и программ"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.curOpacity === "1.0"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Плотные"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setOpacity("1.0", "Плотные") } }
Rectangle { readonly property bool act: win.curOpacity === "0.94"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Стекло"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setOpacity("0.94", "Стекло") } }
Rectangle { readonly property bool act: win.curOpacity === "0.88"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Лёгкие"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setOpacity("0.88", "Лёгкие") } }
}
}
// Размытие (Blur) и Анимации
Rectangle {
width: 634; height: 54; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Размытие (Blur) и плавность анимаций"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Отключи для максимального FPS в тяжёлых играх"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { width: 88; height: 28; color: win.blurEnabled ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: win.blurEnabled ? "Blur: ВКЛ" : "Blur: ВЫКЛ"; color: win.blurEnabled ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.toggleBlur() } }
Rectangle { width: 104; height: 28; color: win.curAnim === "Плавные" ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: win.curAnim === "Плавные" ? "Аним: ВКЛ" : "Аним: ВЫКЛ"; color: win.curAnim === "Плавные" ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setAnimSpeed(win.curAnim === "Плавные" ? "0" : "1", win.curAnim === "Плавные" ? "Выкл" : "Плавные") } }
}
}
}
// ================= 3. ЭКРАН И ВВОД =================
Column {
visible: win.activeTab === "display"; opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
anchors.fill: parent; spacing: 12
Row {
spacing: 8
Text { text: I18n.t(win.uiLang, "tab_disp", "Экран и ввод"); color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "Монитор, мышь и раскладка"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
// Масштаб монитора
Rectangle {
width: 634; height: 56; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Масштаб интерфейса (Display Scale)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "1.0x — нативные 2560x1080 без масштабирования"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.curScale === "1"; width: 74; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "1.0x"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setScale("1") } }
Rectangle { readonly property bool act: win.curScale === "1.25"; width: 74; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "1.25x"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setScale("1.25") } }
}
}
// Чувствительность мыши
Rectangle {
width: 634; height: 56; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Скорость указателя мыши (Sensitivity)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Мгновенная настройка DPI сенсора в Hyprland"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.curSens === "-0.4"; width: 74; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Плавно"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSens("-0.4", "Плавно") } }
Rectangle { readonly property bool act: win.curSens === "0.0"; width: 74; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Норма"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSens("0.0", "Норма") } }
Rectangle { readonly property bool act: win.curSens === "0.45"; width: 74; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Быстро"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSens("0.45", "Быстро") } }
}
}
// Переключение раскладки
Rectangle {
width: 634; height: 56; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Комбинация смены языка (EN / RU)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Выбери удобную клавишу переключения раскладки"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.curKbOpt === "grp:alt_shift_toggle"; width: 88; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Alt + Shift"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setKbOpt("grp:alt_shift_toggle", "Alt + Shift") } }
Rectangle { readonly property bool act: win.curKbOpt === "grp:caps_toggle"; width: 88; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Caps Lock"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setKbOpt("grp:caps_toggle", "Caps Lock") } }
}
}
// Автоблокировка АФК
Rectangle {
width: 634; height: 56; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Сон экрана при бездействии (hypridle)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Отключи на время просмотра фильмов или игры с геймпадом"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 104; height: 28; color: win.idleActive ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
Text { anchors.centerIn: parent; text: win.idleActive ? "ВКЛЮЧЕНО" : "ВЫКЛ (Игра)"; color: win.idleActive ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.toggleIdle() }
}
}
}
// ================= 4. КОМПАНЬОН И ЗВУК =================
Column {
visible: win.activeTab === "companion"; opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
anchors.fill: parent; spacing: 12
Row {
spacing: 8
Text { text: I18n.t(win.uiLang, "tab_snd", "Компаньон и звук"); color: win.textSub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: ">"; color: win.accentColor; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
Text { text: "JINE.EXE & Audio"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
}
// Тумблер звуков
Rectangle {
width: 634; height: 56; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Системные звуки интерфейса (SFX)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Звук открытия окон, переключения столов и скриншота"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 104; height: 28; color: !win.sfxMuted ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1
Text { anchors.centerIn: parent; text: !win.sfxMuted ? "ЗВУК ВКЛ" : "БЕЗ ЗВУКА"; color: !win.sfxMuted ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.toggleSfx() }
}
}
// Выбор звукового пака
Rectangle {
width: 634; height: 56; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Звуковой пресет (Sound Profile)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Studio — чистые системные, Minimal — тихие, Retro — 8-бит"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.curSfxPack === "studio"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Studio"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSfxPack("studio", "Studio") } }
Rectangle { readonly property bool act: win.curSfxPack === "minimal"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Minimal"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSfxPack("minimal", "Minimal") } }
Rectangle { readonly property bool act: win.curSfxPack === "retro"; width: 72; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Retro"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSfxPack("retro", "Retro") } }
}
}
// Болтливость
Rectangle {
width: 634; height: 56; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2
Text { text: "Болтливость KAngel (Таймер JINE.EXE)"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Как часто она сама пишет тебе сообщения"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 8
Rectangle { readonly property bool act: win.sayFreq === "off"; width: 68; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Тихо"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSayInterval("off", "Тихо") } }
Rectangle { readonly property bool act: win.sayFreq === "30m"; width: 68; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Редко"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSayInterval("30m", "Редко") } }
Rectangle { readonly property bool act: win.sayFreq === "10m"; width: 68; height: 28; color: Boolean(parent && parent.act) ? win.accentColor : win.bgSide; border.color: win.borderCol; border.width: 1; Text { anchors.centerIn: parent; text: "Часто"; color: Boolean(parent && parent.act) ? "#140824" : win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: Boolean(parent && parent.act); pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.setSayInterval("10m", "Часто") } }
}
}
// Кнопки проверки реакций
Row {
spacing: 12
Rectangle { width: 203; height: 38; color: win.bgCard; border.color: win.accentColor; border.width: 1; Text { anchors.centerIn: parent; text: "💬 Тест: Фраза"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached([win.home + "/.local/bin/windose-say", "idle"]) } }
Rectangle { width: 203; height: 38; color: win.bgCard; border.color: win.accentColor; border.width: 1; Text { anchors.centerIn: parent; text: "💢 Тест: Ревность"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached([win.home + "/.local/bin/windose-say", "shot_wait"]) } }
Rectangle { width: 203; height: 38; color: win.bgCard; border.color: win.accentColor; border.width: 1; Text { anchors.centerIn: parent; text: "♡ Тест: Похвала"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached([win.home + "/.local/bin/windose-say", "shot_good"]) } }
}
}
// ================= 5. СИСТЕМА И БЭКАП =================
Column {
visible: win.activeTab === "system"; opacity: visible ? 1.0 : 0.0; Behavior on opacity { NumberAnimation { duration: 150 } }
anchors.fill: parent; spacing: 12
Text { text: "Система, обучение и Git-бэкап"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 17 } }
// Тур с дискетой
Rectangle {
width: 634; height: 60; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 3
Text { text: "Запустить вступительную дискету и гид по бару"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Показывает заставку FLOPPY_DRIVE_A и обзор кнопок панели"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 148; height: 30; color: win.accentColor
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
// Перезагрузка Hyprland
Rectangle {
width: 634; height: 60; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 3
Text { text: "Перезагрузить конфигурацию Hyprland"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Сбрасывает временные параметры и перечитывает hyprland.lua"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 148; height: 30; color: win.bgSide; border.color: win.accentColor; border.width: 1
Text { anchors.centerIn: parent; text: "↻ Reload Hypr"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
win.playClick()
Quickshell.execDetached(["hyprctl", "reload"])
win.statusNote = "Hyprland перезагружен!"
}
}
}
}
// Синхронизация в репозиторий
Rectangle {
width: 634; height: 60; color: win.bgCard; border.color: win.borderCol; border.width: 1
Column { x: 16
                                anchors.verticalCenter: parent.verticalCenter; spacing: 3
Text { text: "Синхронизировать настройки с ~/overdose-os"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
Text { text: "Сохраняет все виджеты, темы и скрипты в папку Git-репозитория"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
}
Rectangle {
anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
width: 148; height: 30; color: win.bgSide; border.color: win.accentColor; border.width: 1
Text { anchors.centerIn: parent; text: "💾 Сохранить всё"; color: win.textMain; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: {
win.playClick()
Quickshell.execDetached(["sh", "-c", "cp -r ~/.local/share/windose-* ~/overdose-os/.local/share/ 2>/dev/null; cp ~/.local/bin/windose-* ~/overdose-os/.local/bin/ 2>/dev/null; cp ~/.config/hypr/settings/appearance.lua ~/overdose-os/.config/hypr/settings/ 2>/dev/null"])
win.statusNote = "Сохранено в ~/overdose-os!"
}
}
}
}
}
}
}
}
}
