import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: dock
    anchors { left: true; top: true }
    margins { left: 6; top: Math.max(0, (screen.height - implicitHeight) / 2) }
    implicitWidth: 34
    implicitHeight: 196
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"

    readonly property bool isLight: theme === "light"
    readonly property color bgBox: isLight ? "#f8f0ff" : (theme === "dusk" ? "#1b1f3b" : "#24163b")
    readonly property color borderCol: isLight ? "#7e57c2" : (theme === "dusk" ? "#d88c9a" : "#ff74c6")
    readonly property color iconCol: isLight ? "#2b1252" : (theme === "dusk" ? "#f2d0a9" : "#f5ecff")

    Process {
        id: readTh
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark"]
        stdout: StdioCollector { onStreamFinished: dock.theme = text.trim() || "dark" }
    }

    Timer { interval: 800; running: true; repeat: true; triggeredOnStart: true; onTriggered: { if (!readTh.running) readTh.running = true } }

    Rectangle {
        anchors.fill: parent
        color: dock.bgBox
        border.color: dock.borderCol
        border.width: 2

        Column {
            anchors.centerIn: parent
            spacing: 8

            // Терминал
            Rectangle {
                width: 24; height: 24; color: m1.containsMouse ? dock.borderCol : "transparent"
                Text { anchors.centerIn: parent; text: ""; color: m1.containsMouse ? "#140824" : dock.iconCol; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                MouseArea { id: m1; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["setsid", "-f", "kitty"]) }
            }
            // Файлы
            Rectangle {
                width: 24; height: 24; color: m2.containsMouse ? dock.borderCol : "transparent"
                Text { anchors.centerIn: parent; text: ""; color: m2.containsMouse ? "#140824" : dock.iconCol; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                MouseArea { id: m2; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["setsid", "-f", "xdg-open", dock.home]) }
            }
            // Скриншот
            Rectangle {
                width: 24; height: 24; color: m3.containsMouse ? dock.borderCol : "transparent"
                Text { anchors.centerIn: parent; text: ""; color: m3.containsMouse ? "#140824" : dock.iconCol; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                MouseArea { id: m3; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached([dock.home + "/.local/bin/ocr-area"]) }
            }
            // Буфер обмена
            Rectangle {
                width: 24; height: 24; color: m4.containsMouse ? dock.borderCol : "transparent"
                Text { anchors.centerIn: parent; text: ""; color: m4.containsMouse ? "#140824" : dock.iconCol; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                MouseArea { id: m4; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached([dock.home + "/.local/bin/clip-pick"]) }
            }
            // Настройки
            Rectangle {
                width: 24; height: 24; color: m5.containsMouse ? dock.borderCol : "transparent"
                Text { anchors.centerIn: parent; text: ""; color: m5.containsMouse ? "#140824" : dock.iconCol; font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 } }
                MouseArea { id: m5; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["setsid", "-f", "qs", "-p", dock.home + "/.local/share/windose-settings/shell.qml"]) }
            }
        }
    }
}
