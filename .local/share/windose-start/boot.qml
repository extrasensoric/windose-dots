import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: boot
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string openSfx: home + "/.local/share/ocr-overlay/clip-open.wav"
    readonly property string voiceSfx: home + "/.local/share/ocr-overlay/voice.wav"

    property string theme: "light"
    readonly property bool isNight: theme === "dark"
    property real prog: 0.0
    property real winAlpha: 1.0
    property int logIdx: 0

    readonly property var logs: [
        "INITIALIZING WINDOSE KERNEL v2.06...",
        "MOUNTING KANGEL_VOICE_ENGINE.WAV...",
        "SYNCING HYPRLAND LAYER SHELL...",
        "LOADING STREAMER_SOUL.SYS... OK!"
    ]

    Component.onCompleted: {
        readTheme.running = true
        Quickshell.execDetached(["pw-play", openSfx])
    }

    Process {
        id: readTheme
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo light"]
        stdout: StdioCollector {
            onStreamFinished: boot.theme = text.trim() || "light"
        }
    }

    Timer {
        interval: 28; running: true; repeat: true
        onTriggered: {
            if (boot.prog < 1.0) {
                boot.prog = Math.min(1.0, boot.prog + 0.016)
                const nextIdx = Math.min(boot.logs.length - 1, Math.floor(boot.prog * boot.logs.length))
                if (nextIdx !== boot.logIdx) {
                    boot.logIdx = nextIdx
                    Quickshell.execDetached(["pw-play", boot.voiceSfx])
                }
            } else {
                fadeTimer.start()
                stop()
            }
        }
    }

    Timer {
        id: fadeTimer
        interval: 25; repeat: true
        onTriggered: {
            boot.winAlpha = Math.max(0.0, boot.winAlpha - 0.05)
            if (boot.winAlpha <= 0.0) {
                stop()
                Quickshell.execDetached(["setsid", "-f", "qs", "-p", boot.home + "/.local/share/windose-start/tutorial.qml"])
                Qt.quit()
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: boot.isNight ? "#140824" : "#f8f0ff"
        opacity: boot.winAlpha

        // Центральное окно загрузки WINDOSE
        Item {
            width: 420; height: 240
            anchors.centerIn: parent

            Rectangle { x: 6; y: 6; width: 420; height: 240; color: "#3d1e6d"; opacity: 0.5 }
            Rectangle {
                anchors.fill: parent
                color: boot.isNight ? "#24163b" : "#ffffff"
                border.color: "#ff74c6"; border.width: 3

                // Шапка
                Rectangle {
                    x: 3; y: 3; width: parent.width - 6; height: 24
                    color: "#ff74c6"
                    Text {
                        x: 10; y: 5
                        text: "WINDOSE_BOOT.EXE  //  WELCOME"
                        color: "#3d1e6d"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                }

                // Аватарка
                Rectangle {
                    x: 20; y: 42; width: 96; height: 96
                    color: boot.isNight ? "#180e29" : "#e8d7f5"
                    border.color: "#7e57c2"; border.width: 2
                    clip: true
                    Image {
                        anchors.fill: parent; anchors.margins: 2
                        fillMode: Image.PreserveAspectCrop
                        source: "file://" + boot.home + "/.local/share/windose-jine/" + (boot.isNight ? "night.png" : "calm.png")
                    }
                }

                Text {
                    x: 132; y: 48
                    text: boot.isNight ? "AME // NIGHT OS" : "KANGEL // ANGEL OS"
                    color: boot.isNight ? "#72ecff" : "#d62976"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 15 }
                }

                Text {
                    x: 132; y: 76; width: 268
                    wrapMode: Text.WordWrap
                    text: boot.logs[boot.logIdx]
                    color: boot.isNight ? "#f5ecff" : "#3d1e6d"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
                }

                // Прогресс-бар загрузки
                Rectangle {
                    x: 20; y: 162; width: 380; height: 22
                    color: boot.isNight ? "#140824" : "#e8d7f5"
                    border.color: "#3d1e6d"; border.width: 2

                    Rectangle {
                        x: 3; y: 3
                        height: parent.height - 6
                        width: (parent.width - 6) * boot.prog
                        color: "#ff74c6"
                    }
                }

                Text {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 16 }
                    text: "LOADING... " + Math.round(boot.prog * 100) + "%"
                    color: boot.isNight ? "#a9eeff" : "#5e3a8c"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
            }
        }
    }
}
