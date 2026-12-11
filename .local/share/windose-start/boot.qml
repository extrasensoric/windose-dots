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

    property real insertOffset: -140
    property real prog: 0.0
    property real winAlpha: 1.0
    property int stepIdx: 0

    readonly property var msgs: [
        "Вставляем дискету в привод A: ...",
        "Читаем сектор: WINDOSE_OS.SYS...",
        "Распаковка души KAngel...",
        "Диск прочитан! Запускаю~"
    ]

    Component.onCompleted: {
        readTheme.running = true
        Quickshell.execDetached([home + "/.local/bin/windose-sfx", "open"])
        insertAnim.start()
    }

    Process {
        id: readTheme
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo light"]
        stdout: StdioCollector {
            onStreamFinished: boot.theme = text.trim() || "light"
        }
    }

    // Плавный заезд дискеты в дисковод без вращения
    NumberAnimation {
        id: insertAnim
        target: boot
        property: "insertOffset"
        from: -140; to: 0
        duration: 850
        easing.type: Easing.OutBounce
        onFinished: loadTimer.start()
    }

    Timer {
        id: loadTimer
        interval: 32; repeat: true
        onTriggered: {
            if (boot.prog < 1.0) {
                boot.prog = Math.min(1.0, boot.prog + 0.018)
                const next = Math.min(boot.msgs.length - 1, Math.floor(boot.prog * boot.msgs.length))
                if (next !== boot.stepIdx) {
                    boot.stepIdx = next
                    Quickshell.execDetached([boot.home + "/.local/bin/windose-sfx", "voice"])
                }
            } else {
                stop()
                fadeTimer.start()
            }
        }
    }

    Timer {
        id: fadeTimer
        interval: 24; repeat: true
        onTriggered: {
            boot.winAlpha = Math.max(0.0, boot.winAlpha - 0.05)
            if (boot.winAlpha <= 0.0) {
                stop()
                if (!Quickshell.env("WINDOSE_BOOT_LOGIN")) {
                    Quickshell.execDetached(["setsid", "-f", "qs", "-p", boot.home + "/.local/share/windose-start/tutorial.qml"])
                }
                Qt.quit()
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: boot.isNight ? "#140824" : "#f8f0ff"
        opacity: boot.winAlpha

        Item {
            width: 440; height: 320
            anchors.centerIn: parent

            Rectangle { x: 6; y: 6; width: 440; height: 320; color: "#3d1e6d"; opacity: 0.55 }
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
                        text: "FLOPPY_DRIVE_A:  //  WINDOSE"
                        color: "#140824"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                }

                // Большая пиксельная розовая дискета (144x144)
                Canvas {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 42 + boot.insertOffset }
                    width: 144; height: 144
                    opacity: Math.max(0.0, 1.0 + boot.insertOffset / 140.0)

                    onPaint: {
                        const c = getContext("2d")
                        c.clearRect(0, 0, 144, 144)
                        const p = 6 // размер одного пикселя 6x6

                        function px(x, y, w, h, col) {
                            c.fillStyle = col
                            c.fillRect(x * p, y * p, w * p, h * p)
                        }

                        // Тёмно-фиолетовый пиксельный контур (сетка 24x24)
                        px(2, 1, 19, 1, "#3d1e6d")
                        px(1, 2, 1, 20, "#3d1e6d")
                        px(22, 3, 1, 19, "#3d1e6d")
                        px(2, 22, 20, 1, "#3d1e6d")
                        px(21, 2, 1, 1, "#3d1e6d") // скошенный угол

                        // Ярко-розовый корпус дискеты
                        px(2, 2, 19, 20, "#ff74c6")
                        px(21, 3, 1, 19, "#ff74c6")
                        // Светло-розовый блик сверху и слева
                        px(2, 2, 19, 1, "#ffb3df")
                        px(2, 2, 1, 20, "#ffb3df")
                        // Глубокая розовая тень снизу и справа
                        px(2, 21, 20, 1, "#d62976")
                        px(21, 3, 1, 19, "#d62976")

                        // Металлическая шторка сверху
                        px(6, 2, 11, 7, "#3d1e6d")
                        px(7, 2, 9, 6, "#f5ecff")
                        px(7, 2, 9, 1, "#ffffff")
                        // Прорезь на шторке
                        px(13, 3, 2, 4, "#3d1e6d")

                        // Белая этикетка снизу
                        px(4, 11, 16, 10, "#3d1e6d")
                        px(5, 12, 14, 9, "#fff7fc")
                        // Неоново-циановая полоска на этикетке
                        px(5, 12, 14, 2, "#72ecff")
                        // Пиксельное сердечко и строчки на этикетке
                        px(7, 16, 1, 1, "#ff3b8d")
                        px(9, 16, 1, 1, "#ff3b8d")
                        px(7, 17, 3, 1, "#ff3b8d")
                        px(8, 18, 1, 1, "#ff3b8d")

                        px(12, 16, 5, 1, "#7e57c2")
                        px(12, 18, 4, 1, "#b388ff")
                    }
                }

                // Текст статуса
                Text {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 204 }
                    text: boot.msgs[boot.stepIdx]
                    color: boot.isNight ? "#72ecff" : "#d62976"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
                }

                // Пиксельная шкала чтения дискеты
                Rectangle {
                    x: 30; y: 236; width: 380; height: 22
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
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 22 }
                    text: "SECTOR: " + Math.round(boot.prog * 100) + "%"
                    color: boot.isNight ? "#a9eeff" : "#5e3a8c"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
            }
        }
    }
}
