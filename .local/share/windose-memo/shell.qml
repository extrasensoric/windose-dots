import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

FloatingWindow {
    id: win
    title: "MEMO.EXE // over // DOSE"
    implicitWidth: 380
    implicitHeight: 420
    color: "transparent"

    property string theme: "dark"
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
        command: ["sh", "-c", "cat ~/.config/windose-theme 2>/dev/null || echo dark"]
        stdout: StdioCollector { onStreamFinished: win.theme = text.trim() || "dark" }
    }

    Process {
        id: loadProc
        command: ["sh", "-c", "[ -f ~/.config/overdose-memo.txt ] && cat ~/.config/overdose-memo.txt || printf '♡ План на стрим:\\n- Проверить звук\\n- Выкатить over // DOSE v1.2\\n'"]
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
    Component.onCompleted: { themeProc.running = true; loadProc.running = true }

    Rectangle {
        anchors.fill: parent
        color: win.wBg; border.color: win.wBorder; border.width: 2
        Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: "#ffffff"; opacity: 0.65 }
        Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: "#ffffff"; opacity: 0.65 }

        Rectangle {
            x: 4; y: 4; width: parent.width - 8; height: 26; color: win.wHeader
            Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "📝 MEMO.EXE // Блокнот"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
            Rectangle {
                anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                width: 18; height: 18; color: "#ff5c8a"; border.color: "#36124d"; border.width: 1
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.saveNow(); Qt.quit() } }
            }
        }

        Rectangle {
            anchors { fill: parent; topMargin: 38; leftMargin: 12; rightMargin: 12; bottomMargin: 42 }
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
                    onTextChanged: {
                        if (win.loaded) {
                            win.saveStatus = "Печатаем..."
                            debounceSave.restart()
                        }
                    }
                }
            }
        }

        Item {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 12; rightMargin: 12; bottomMargin: 8 }
            height: 26
            Text { anchors.verticalCenter: parent.verticalCenter; text: win.saveStatus; color: win.wSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }

            Row {
                anchors.right: parent.right; spacing: 6
                Rectangle {
                    width: 84; height: 24; color: win.wCard; border.color: win.wBorder; border.width: 1
                    Text { anchors.centerIn: parent; text: "+ Пункт ♡"; color: win.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { memoArea.append("- "); memoArea.forceActiveFocus() } }
                }
                Rectangle {
                    width: 78; height: 24; color: win.wCard; border.color: win.wBorder; border.width: 1
                    Text { anchors.centerIn: parent; text: "Очистить"; color: win.wSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { memoArea.text = ""; win.saveNow() } }
                }
            }
        }
    }
}
