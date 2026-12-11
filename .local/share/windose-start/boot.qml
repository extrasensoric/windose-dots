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
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string userName: Quickshell.env("USER") || "user"
    readonly property string openSfx: home + "/.local/share/ocr-overlay/clip-open.wav"
    readonly property string voiceSfx: home + "/.local/share/ocr-overlay/voice.wav"
    readonly property string tsunSfx: home + "/.local/share/ocr-overlay/tsun.wav"
    readonly property string hoverSfx: home + "/.local/share/ocr-overlay/hover.wav"

    property string theme: "light"
    readonly property bool isNight: theme === "dark"

    // Стадии: INSERT -> ASK -> UNLOCK
    property string stage: "INSERT"
    property real spinAngle: 0
    property real insertOffset: -110
    property real winAlpha: 1.0
    property int shakeStep: 0
    property real shakeX: 0
    property string errText: ""
    property bool checking: false

    Component.onCompleted: {
        readTheme.running = true
        Quickshell.execDetached(["pw-play", openSfx])
        insertAnim.start()
    }

    Process {
        id: readTheme
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo light"]
        stdout: StdioCollector {
            onStreamFinished: boot.theme = text.trim() || "light"
        }
    }

    // Анимация вставки дискеты
    NumberAnimation {
        id: insertAnim
        target: boot
        property: "insertOffset"
        from: -110; to: 0
        duration: 750
        easing.type: Easing.OutBounce
        onFinished: stageTimer.start()
    }

    Timer {
        id: stageTimer
        interval: 1100
        onTriggered: {
            boot.stage = "ASK"
            Quickshell.execDetached(["pw-play", boot.voiceSfx])
            passInput.forceActiveFocus()
        }
    }

    // Вращение дискеты
    Timer {
        interval: 16; running: true; repeat: true
        onTriggered: boot.spinAngle = (boot.spinAngle + 3.2) % 360
    }

    // Тряска при неверном пароле
    Timer {
        id: shakeTimer
        interval: 28; repeat: true
        onTriggered: {
            boot.shakeStep -= 1
            if (boot.shakeStep <= 0) {
                stop(); boot.shakeX = 0; return
            }
            boot.shakeX = (boot.shakeStep % 2 === 0 ? 1 : -1) * 7
        }
    }

    // Проверка пароля текущего пользователя через PAM (su)
    Process {
        id: authProc
        property string attempt: ""
        command: ["python3", "-c", "import pty, os, sys; pw = sys.argv[1]; pid, fd = pty.fork(); os.execvp('su', ['su', '-c', 'true', os.environ['USER']]) if pid == 0 else (os.read(fd, 1024), os.write(fd, (pw + '\\n').encode()), sys.exit(0 if os.waitpid(pid, 0)[1] == 0 else 1))", attempt]
        onExited: (code, status) => {
            boot.checking = false
            if (code === 0) {
                boot.stage = "UNLOCK"
                boot.errText = ""
                Quickshell.execDetached(["pw-play", boot.voiceSfx])
                fadeTimer.start()
            } else {
                boot.errText = "Неверный пароль! Попробуй ещё раз~"
                passInput.text = ""
                boot.shakeStep = 10
                Quickshell.execDetached(["pw-play", boot.tsunSfx])
                shakeTimer.restart()
            }
        }
    }

    function submitPassword() {
        if (boot.checking || boot.stage !== "ASK") return
        if (!passInput.text) {
            boot.errText = "Введи пароль, не стесняйся~"
            boot.shakeStep = 8
            shakeTimer.restart()
            return
        }
        boot.checking = true
        boot.errText = "Читаю сектор дискеты..."
        authProc.attempt = passInput.text
        authProc.running = true
    }

    Timer {
        id: fadeTimer
        interval: 24; repeat: true
        onTriggered: {
            boot.winAlpha = Math.max(0.0, boot.winAlpha - 0.05)
            if (boot.winAlpha <= 0.0) {
                stop()
                // Запускаем обучение только если это не обычный логин-экран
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
            width: 460; height: 340
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: boot.shakeX

            Rectangle { x: 6; y: 6; width: 460; height: 340; color: "#3d1e6d"; opacity: 0.55 }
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
                        color: "#3d1e6d"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                }

                // Анимированная 8-битная дискета
                Item {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 44 + boot.insertOffset }
                    width: 96; height: 96
                    opacity: Math.max(0.0, 1.0 + boot.insertOffset / 110.0)

                    // 3D-вращение по горизонтали (имитация поворота диска)
                    transform: Scale {
                        origin.x: 48; origin.y: 48
                        xScale: Math.max(0.18, Math.abs(Math.cos(boot.spinAngle * Math.PI / 180)))
                    }

                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const c = getContext("2d")
                            c.clearRect(0, 0, 96, 96)
                            // Корпус дискеты
                            c.fillStyle = "#3d1e6d"; c.fillRect(8, 8, 80, 80)
                            c.fillStyle = "#b388ff"; c.fillRect(12, 12, 72, 72)
                            // Металлическая шторка сверху
                            c.fillStyle = "#e8d7f5"; c.fillRect(26, 12, 44, 26)
                            c.fillStyle = "#3d1e6d"; c.fillRect(54, 16, 10, 18)
                            // Этикетка снизу
                            c.fillStyle = "#fff7fc"; c.fillRect(20, 46, 56, 34)
                            c.fillStyle = "#ff74c6"; c.fillRect(20, 46, 56, 8)
                            // Полоски текста на этикетке
                            c.fillStyle = "#7e57c2"
                            c.fillRect(26, 60, 44, 3)
                            c.fillRect(26, 67, 32, 3)
                            c.fillRect(26, 74, 38, 3)
                        }
                    }
                }

                // Статус: Вставляем дискету...
                Text {
                    visible: boot.stage === "INSERT"
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 162 }
                    text: "Вставляем дискету..."
                    color: boot.isNight ? "#72ecff" : "#d62976"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 15 }
                }

                // Форма ввода пароля
                Column {
                    visible: boot.stage === "ASK" || boot.stage === "UNLOCK"
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 152 }
                    width: 400
                    spacing: 10

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: boot.stage === "UNLOCK"
                            ? "Доступ разрешён! Читаю данные с дискеты~"
                            : "Для того чтобы дискета запустилась нужен пароль"
                        color: boot.isNight ? "#f5ecff" : "#3d1e6d"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
                    }

                    Text {
                        visible: boot.stage === "ASK"
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: "Подсказка: нужен пароль от юзера \"" + boot.userName + "\""
                        color: boot.isNight ? "#d4a5c7" : "#7a4968"
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
                    }

                    // Поле ввода пароля
                    Rectangle {
                        visible: boot.stage === "ASK"
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 280; height: 34
                        color: boot.isNight ? "#140824" : "#f3e6ff"
                        border.color: passInput.activeFocus ? "#ff3b8d" : "#7e57c2"
                        border.width: 2

                        TextInput {
                            id: passInput
                            anchors { fill: parent; margins: 8 }
echoMode: TextInput.Password
passwordCharacter: "♥"
color: boot.isNight ? "#72ecff" : "#3d1e6d"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
onAccepted: boot.submitPassword()
}
}
// Сообщение об ошибке / статусе
Text {
visible: boot.errText !== ""
width: parent.width
horizontalAlignment: Text.AlignHCenter
text: boot.errText
color: "#ff3b8d"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
// Кнопка запуска дискеты
Item {
visible: boot.stage === "ASK"
anchors.horizontalCenter: parent.horizontalCenter
width: 150; height: 30
Rectangle {
x: goMa.pressed ? 2 : 0; y: goMa.pressed ? 2 : 0
width: 150; height: 30
color: goMa.containsMouse ? "#ff3b8d" : "#ff74c6"
border.color: "#3d1e6d"; border.width: 2
Text {
anchors.centerIn: parent
text: boot.checking ? "ПРОВЕРКА..." : "ЗАПУСТИТЬ ▶"
color: goMa.containsMouse ? "#ffffff" : "#3d1e6d"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
}
}
MouseArea {
id: goMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onEntered: Quickshell.execDetached(["pw-play", boot.hoverSfx])
onClicked: boot.submitPassword()
}
}
}
}
}
}
}
