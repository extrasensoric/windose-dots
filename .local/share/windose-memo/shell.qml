import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: win
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-memo"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region { item: card }

    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"
    property string saveStatus: "Автосохранение ♡"
    property bool loaded: false

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color wBg:     isLight ? "#fff5fc" : (isDusk ? "#24123b" : "#180b2b")
    readonly property color wCard:   isLight ? "#ffe8f6" : (isDusk ? "#321a52" : "#22103d")
    readonly property color wHeader: isLight ? "#ff77c2" : (isDusk ? "#6b329c" : "#3d186e")
    readonly property color wAccent: isLight ? "#ff3ea5" : (isDusk ? "#ff94c8" : "#f498cc")
    readonly property color wBorder: isLight ? "#4d1d66" : (isDusk ? "#ff94c8" : "#f498cc")
    readonly property color wText:   isLight ? "#36124d" : "#fff0f8"
    readonly property color wSub:    isLight ? "#7a4499" : "#b896d4"

    Process {
        id: themeProc
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); win.theme = sp[0] || "dark"; if (sp[1]) win.lang = sp[1] } }
    }

    Process {
        id: loadProc
        command: ["sh", "-c", "[ -f ~/.config/overdose-memo.txt ] && cat ~/.config/overdose-memo.txt || printf '♡ Заметки over // DOSE:\\n- Нажать Super+G чтобы покормить KAngel\\n- Проверить Super+H если забыл клавиши\\n'"]
        stdout: StdioCollector {
            onStreamFinished: {
                memoArea.text = text
                win.loaded = true
                win.saveStatus = "Готово ♡"
            }
        }
    }

    Process {
        id: saveProc
        onExited: win.saveStatus = "Сохранено ♡"
    }

    function saveNow() {
        if (!win.loaded) return
        saveProc.command = ["sh", "-c", "printf '%s' \"$1\" > ~/.config/overdose-memo.txt", "sh", memoArea.text]
        saveProc.running = true
    }

    Timer { id: debounceSave; interval: 350; onTriggered: win.saveNow() }
        Process {
        id: liveThemePoll
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); if (sp[0] && win.theme !== sp[0]) win.theme = sp[0]; if (sp[1]) win.lang = sp[1] } }
    }
    Timer { interval: 600; running: true; repeat: true; onTriggered: { if (!liveThemePoll.running) liveThemePoll.running = true } }

    Component.onCompleted: { themeProc.running = true; loadProc.running = true; memoArea.forceActiveFocus() }

    Rectangle {
        id: card
        x: Math.max(40, (win.width - width) / 2)
        y: Math.max(40, (win.height - height) / 2)
        width: 380; height: 400
        color: win.wBg; border.color: win.wBorder; border.width: 2

        // Шапка с перетаскиванием мышкой
        Rectangle {
            x: 2; y: 2; width: parent.width - 4; height: 24; color: win.wHeader
            Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "📝 MEMO.EXE // Блокнот"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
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
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.saveNow(); Qt.quit() } }
            }
        }

        // Текстовое поле
        Rectangle {
            anchors { fill: parent; topMargin: 34; leftMargin: 10; rightMargin: 10; bottomMargin: 38 }
            color: win.wCard; border.color: win.wBorder; border.width: 1
            ScrollView {
                anchors { fill: parent; margins: 8 }
                TextArea {
                    id: memoArea
                    wrapMode: TextEdit.Wrap
                    color: win.wText
                    selectionColor: win.wAccent
                    selectedTextColor: "#140824"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 }
                    background: null
                    Keys.onEscapePressed: { win.saveNow(); Qt.quit() }
                    onTextChanged: {
                        if (win.loaded) {
                            win.saveStatus = "Печатаем..."
                            debounceSave.restart()
                        }
                    }
                }
            }
        }

        // Нижняя панель
        Item {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 10; rightMargin: 10; bottomMargin: 6 }
            height: 24
            Text { anchors.verticalCenter: parent.verticalCenter; text: win.saveStatus; color: win.wSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
            Row {
                anchors.right: parent.right; spacing: 6
                Rectangle {
                    width: 82; height: 22; color: win.wCard; border.color: win.wBorder; border.width: 1
                    Text { anchors.centerIn: parent; text: "+ Пункт ♡"; color: win.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { memoArea.append("- "); memoArea.forceActiveFocus() } }
                }
                Rectangle {
                    width: 74; height: 22; color: win.wCard; border.color: win.wBorder; border.width: 1
                    Text { anchors.centerIn: parent; text: (win.isEn ? "Clear" : "Очистить"); color: win.wSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { memoArea.text = ""; win.saveNow() } }
                }
            }
        }
    }
}
