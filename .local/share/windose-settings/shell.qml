import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: win
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string hoverSfx: home + "/.local/share/ocr-overlay/hover.wav"
    readonly property string openSfx: home + "/.local/share/ocr-overlay/clip-open.wav"

    property string currentTheme: "light"

    Component.onCompleted: {
        Quickshell.execDetached(["pw-play", openSfx])
        readTheme.running = true
    }

    Process {
        id: readTheme
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo light"]
        stdout: StdioCollector {
            onStreamFinished: win.currentTheme = text.trim() || "light"
        }
    }

    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }

    Rectangle { anchors.fill: parent; color: "#140824"; opacity: 0.45 }
    MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

    Item {
        width: 340; height: 230
        anchors.centerIn: parent

        Rectangle { x: 5; y: 5; width: 340; height: 230; color: "#3d1e6d"; opacity: 0.6 }
        Rectangle {
            anchors.fill: parent
            color: win.currentTheme === "light" ? "#f8f0ff" : "#24163b"
            border.color: "#3d1e6d"; border.width: 3

            // Шапка
            Rectangle {
                x: 3; y: 3; width: parent.width - 6; height: 24
                color: "#ff74c6"
                Text {
                    x: 8; y: 5
                    text: "SETTINGS.EXE  //  WINDOSE"
                    color: "#3d1e6d"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
                Text {
                    anchors { right: parent.right; rightMargin: 8; top: parent.top; topMargin: 4 }
                    text: "[×]"
                    color: "#3d1e6d"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                }
            }

            Text {
                x: 18; y: 38
                text: "ВЫБОР ТЕМЫ ОФОРМЛЕНИЯ:"
                color: win.currentTheme === "light" ? "#3d1e6d" : "#f5ecff"
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
            }

            // Две кнопки выбора темы
            Row {
                x: 18; y: 64; spacing: 12

                // Светлая тема
                Rectangle {
                    width: 146; height: 64
                    color: win.currentTheme === "light" ? "#9bf2ff" : "#e8d7f5"
                    border.color: "#3d1e6d"; border.width: win.currentTheme === "light" ? 3 : 2
                    Text {
                        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 12 }
                        text: "☀ KANGEL DAY"
                        color: "#3d1e6d"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                    Text {
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 }
                        text: "пастель / облака"
                        color: "#5e3a8c"
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 }
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: Quickshell.execDetached(["pw-play", win.hoverSfx])
                        onClicked: {
                            win.currentTheme = "light"
                            Quickshell.execDetached([win.home + "/.local/bin/windose-theme", "light"])
                        }
                    }
                }

                // Тёмная тема
                Rectangle {
                    width: 146; height: 64
                    color: win.currentTheme === "dark" ? "#4d2f7a" : "#24163b"
                    border.color: win.currentTheme === "dark" ? "#ff74c6" : "#3d1e6d"
                    border.width: win.currentTheme === "dark" ? 3 : 2
                    Text {
                        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 12 }
                        text: "☾ AME NIGHT"
                        color: "#f5ecff"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                    Text {
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 }
                        text: "неон / глубокий фиолет"
                        color: "#a9eeff"
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 }
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: Quickshell.execDetached(["pw-play", win.hoverSfx])
                        onClicked: {
                            win.currentTheme = "dark"
                            Quickshell.execDetached([win.home + "/.local/bin/windose-theme", "dark"])
                        }
                    }
                }
            }

            // Нижняя кнопка: обновить бэкап/репозиторий
            Rectangle {
                x: 18; y: 146; width: 304; height: 32
                color: repMa.containsMouse ? "#ff94d4" : "#ff74c6"
                border.color: "#3d1e6d"; border.width: 2
                Text {
                    anchors.centerIn: parent
                    text: "💾 ОБНОВИТЬ ~/windose-dots"
                    color: "#3d1e6d"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
                MouseArea {
                    id: repMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onEntered: Quickshell.execDetached(["pw-play", win.hoverSfx])
                    onClicked: {
                        Quickshell.execDetached(["sh", "-c", "cp -r ~/.local/share/windose-* ~/.local/bin/windose-* ~/.config/hypr/hyprpaper.conf ~/windose-dots/ 2>/dev/null; ~/.local/bin/windose-say 'настройки сохранены в репозиторий~'"])
                    }
                }
            }

            Text {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 10 }
                text: "нажми [ESC] чтобы закрыть"
                color: win.currentTheme === "light" ? "#7e57c2" : "#9c82c4"
                font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
            }
        }
    }
}
