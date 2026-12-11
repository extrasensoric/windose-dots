import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: tut
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string hoverSfx: home + "/.local/share/ocr-overlay/hover.wav"
    readonly property string voiceSfx: home + "/.local/share/ocr-overlay/voice.wav"

    property string theme: "light"
    readonly property bool isNight: theme === "dark"
    property int stepIdx: 0

    // Шаги обучения с привязкой к координатам кнопок на баре (2560x1080)
    readonly property var steps: [
        {
            intro: true,
            cx: tut.width / 2, cy: tut.height / 2, r: 0,
            title: "ПРИВЕТ! ДОБРО ПОЖАЛОВАТЬ В WINDOSE~",
            desc: "На дискете оказалась я! Сейчас я проведу тебе небольшой тур по твоему новому рабочему столу и расскажу, за что тут отвечает каждая кнопочка. Готов? Жми далее~"
        },
        {
            cx: 61, cy: tut.height - 15, r: 58,
            title: "КНОПКА [ ♥ WINDOSE ]",
            desc: "Это твое меню. Тут живет мини версия нашего ангела. Он добрый и показывает тебе когда тебе пишет К-Ангел. Если ты её разозлишь она тебе выключит меню. Я предупредил."
        },
        {
            cx: 205, cy: tut.height - 15, r: 88,
            title: "РАБОЧИЕ СТОЛЫ [ 1 — 5 ]",
            desc: "Переключение твоих пространств. Точка снизу значит, что там открыто окно. Не теряй там свои игры и вкладки~"
        },
        {
            cx: tut.width - 420, cy: tut.height - 15, r: 95,
            title: "МИНИ-ПЛЕЕР [ ♪ MPRIS ]",
            desc: "Наведи курсор, если название трека не влезает — оно побежит строкой. А если нажмёшь на название, вылетит полноценный PLAYER.EXE с обложкой."
        },
        {
            cx: tut.width - 54, cy: tut.height - 15, r: 24,
            title: "НАСТРОЙКИ [ ⚙ ]",
            desc: "Тут живёт SETTINGS.EXE. Одним кликом перекрашивает весь твой мир из светлого рая KAngel в тёмную ночь Амэ и обратно."
        },
        {
            cx: tut.width - 22, cy: tut.height - 15, r: 24,
            title: "ВЫХОД [ × ]",
            desc: "Запускает EXIT.EXE. Выбирай с умом — остальные кнопки треснут, а я прослежу, куда ты собрался уходить~"
        }
    ]

    readonly property var curStep: steps[stepIdx]

    Component.onCompleted: {
        readTheme.running = true
        Quickshell.execDetached(["pw-play", voiceSfx])
    }

    Process {
        id: readTheme
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo light"]
        stdout: StdioCollector {
            onStreamFinished: tut.theme = text.trim() || "light"
        }
    }

    function nextStep() {
        Quickshell.execDetached(["pw-play", hoverSfx])
        if (stepIdx + 1 < steps.length) {
            stepIdx += 1
            Quickshell.execDetached(["pw-play", voiceSfx])
            dimCanvas.requestPaint()
        } else {
            Qt.quit()
        }
    }

    Shortcut { sequence: "Return"; onActivated: tut.nextStep() }
    Shortcut { sequence: "Space"; onActivated: tut.nextStep() }
    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }

    // Затемнение экрана с пиксельным вырезом-кругом вокруг выбранной кнопки
    Canvas {
        id: dimCanvas
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d")
            c.clearRect(0, 0, width, height)

            // Полупрозрачная тёмная вуаль
            c.fillStyle = "rgba(18, 8, 34, 0.62)"
            c.fillRect(0, 0, width, height)

            if (tut.curStep.intro) return

            // Вырезаем пиксельный круг вокруг кнопки
            const cx = tut.curStep.cx
            const cy = tut.curStep.cy
            const r = tut.curStep.r
            const step = 4

            c.globalCompositeOperation = "destination-out"
            for (let y = cy - r; y <= cy + r; y += step) {
                for (let x = cx - r; x <= cx + r; x += step) {
                    const dx = x - cx
                    const dy = y - cy
                    if (dx * dx + dy * dy <= r * r) {
                        c.fillStyle = "rgba(0,0,0,1)"
                        c.fillRect(x, y, step, step)
                    }
                }
            }

            // Рисуем неоново-розовый пиксельный контур круга
            c.globalCompositeOperation = "source-over"
            for (let a = 0; a < 360; a += 4) {
                const rad = a * Math.PI / 180
                const px = Math.round((cx + Math.cos(rad) * r) / 4) * 4
                const py = Math.round((cy + Math.sin(rad) * r) / 4) * 4
                c.fillStyle = "#ff3b8d"
                c.fillRect(px, py, 4, 4)
            }
        }
    }

    // Карточка подсказки под кругом
    Item {
        id: cardBox
        width: 410; height: 196
        x: tut.curStep.intro ? (tut.width - width) / 2 : Math.max(24, Math.min(tut.width - width - 24, tut.curStep.cx - width / 2))
        y: tut.curStep.intro ? (tut.height - height) / 2 : (tut.curStep.cy - tut.curStep.r - height - 22)

        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }

        Rectangle { x: 6; y: 6; width: 410; height: 196; color: "#0c0417"; opacity: 0.75 }
        Rectangle {
            anchors.fill: parent
            color: tut.isNight ? "#24163b" : "#f8f0ff"
            border.color: "#ff3b8d"; border.width: 3

            // Шапка окна
            Rectangle {
                x: 3; y: 3; width: parent.width - 6; height: 24
                color: "#ff74c6"
                Text {
                    x: 10; y: 5
                    text: "GUIDE.EXE  //  ШАГ " + (tut.stepIdx + 1) + " ИЗ " + tut.steps.length
                    color: "#3d1e6d"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
                Text {
                    anchors { right: parent.right; rightMargin: 8; top: parent.top; topMargin: 4 }
                    text: "[ESC]"
                    color: "#3d1e6d"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                }
            }

            // Аватарка KAngel / Ame
            Rectangle {
                x: 14; y: 38; width: 84; height: 84
                color: tut.isNight ? "#180e29" : "#e8d7f5"
                border.color: "#7e57c2"; border.width: 2
                clip: true
                Image {
                    anchors.fill: parent; anchors.margins: 2
                    fillMode: Image.PreserveAspectCrop
                    source: "file://" + tut.home + "/.local/share/windose-jine/" + (tut.isNight ? "night.png" : "calm.png")
                }
            }

            // Заголовок кнопки (розово-красный)
            Text {
                x: 110; y: 38; width: 286
                text: tut.curStep.title
                color: "#ff3b8d"
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
            }

            // Описание кнопки (серо-розовый цвет)
            Text {
                x: 110; y: 60; width: 286
                wrapMode: Text.WordWrap
                lineHeight: 1.25
                text: tut.curStep.desc
                color: tut.isNight ? "#d4a5c7" : "#7a4968"
                font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
            }

            // 8-битная кнопка ДАЛЕЕ
            Item {
                width: 126; height: 30
                anchors { right: parent.right; rightMargin: 14; bottom: parent.bottom; bottomMargin: 12 }

                Rectangle {
                    x: nextMa.pressed ? 2 : 0; y: nextMa.pressed ? 2 : 0
                    width: 126; height: 30
                    color: nextMa.containsMouse ? "#ff3b8d" : "#ff74c6"
                    border.color: "#3d1e6d"; border.width: 2
                    // 3D-фаска Win95
                    Rectangle { x: 2; y: 2; width: parent.width - 4; height: 2; color: nextMa.pressed ? "#991f52" : "#ffe6f5" }
                    Rectangle { x: 2; y: 2; width: 2; height: parent.height - 4; color: nextMa.pressed ? "#991f52" : "#ffe6f5" }
                    Rectangle { x: 2; y: parent.height - 4; width: parent.width - 4; height: 2; color: nextMa.pressed ? "#ffe6f5" : "#991f52" }
                    Rectangle { x: parent.width - 4; y: 2; width: 2; height: parent.height - 4; color: nextMa.pressed ? "#ffe6f5" : "#991f52" }

                    Text {
                        anchors.centerIn: parent
                        text: (tut.stepIdx + 1 < tut.steps.length) ? "ДАЛЕЕ ▶" : "ПОНЯТНО ♥"
                        color: nextMa.containsMouse ? "#ffffff" : "#3d1e6d"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                    }
                }

                MouseArea {
                    id: nextMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: Quickshell.execDetached(["pw-play", tut.hoverSfx])
                    onClicked: tut.nextStep()
                }
            }
        }
    }
}
