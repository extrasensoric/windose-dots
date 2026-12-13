import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: lock
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-bootlock"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    color: "#120824"

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string user: Quickshell.env("USER") || "ayanami"
    readonly property string okSfx: home + "/.local/share/ocr-overlay/clip-open.wav"
    readonly property string errSfx: home + "/.local/share/ocr-overlay/crack.wav"

    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"
    property string clockStr: Qt.formatDateTime(new Date(), "HH:mm")
    property string dateStr: Qt.formatDateTime(new Date(), "dddd, dd MMMM yyyy")
    property string statusMsg: isEn ? "Enter password to start session ♡" : "Введите пароль для старта сессии ♡"
    property bool isError: false
    property bool checking: false
    property real shakeX: 0
    property real tSec: 0

    readonly property bool isLight: theme === "light"
    readonly property color skyTop: isLight ? "#c6d8ff" : "#120726"
    readonly property color skyBot: isLight ? "#ffe0f4" : "#2d1452"
    readonly property color cardBg: isLight ? "#fff5fc" : "#1a0c30"
    readonly property color hdrBg:  isLight ? "#ff74c6" : "#3d186e"
    readonly property color acc:    isLight ? "#ff3ea5" : "#ff74c6"
    readonly property color acc2:   isLight ? "#8a4fff" : "#72ecff"
    readonly property color txt:    isLight ? "#36124d" : "#fff0f8"

    // 60 FPS таймер анимации неба, облаков, звёзд и метеоров
    Timer {
        interval: 16; running: true; repeat: true
        onTriggered: {
            lock.tSec += 0.016
            skyCanvas.requestPaint()
        }
    }

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            lock.clockStr = Qt.formatDateTime(new Date(), "HH:mm")
            lock.dateStr = Qt.formatDateTime(new Date(), "dddd, dd MMMM yyyy")
        }
    }

    Process {
        id: themeProc
        command: ["sh", "-c", "printf "%s|%s" "$(cat ~/.config/windose-theme 2>/dev/null || echo dark)" "$($HOME/.local/bin/windose-lang get)""]
        stdout: StdioCollector { onStreamFinished: let sp = text.trim().split("|"); lock.theme = sp[0] || "dark"; if (sp[1]) lock.lang = sp[1] }
    }

    // Проверка пароля через PAM / su без вывода в лог
    Process {
        id: authProc
        onExited: (code, status) => {
            lock.checking = false
            if (code === 0) {
                lock.isError = false
                lock.statusMsg = lock.isEn ? "Access granted! Welcome to the stream ♡" : "Доступ разрешён! Добро пожаловать в поток ♡"
                Quickshell.execDetached(["pw-play", lock.okSfx])
                fadeOutAnim.start()
            } else {
                lock.isError = true
                lock.statusMsg = lock.isEn ? "Wrong password! Try again (＞﹏＜)" : "Неверный пароль! Попробуй ещё раз (＞﹏＜)"
                passInp.text = ""
                Quickshell.execDetached(["pw-play", lock.errSfx])
                shakeAnim.start()
            }
        }
    }

    function tryUnlock() {
        if (checking || passInp.text === "") return
        checking = true
        isError = false
        statusMsg = "Проверка пароля..."
        authProc.command = ["python3", "-c",
            "import sys, subprocess; p = subprocess.run(['su', '-c', 'true', sys.argv[1]], input=sys.argv[2]+'\\n', text=True, capture_output=True); sys.exit(p.returncode)",
            lock.user, passInp.text]
        authProc.running = true
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: lock; property: "shakeX"; to: -12; duration: 45 }
        NumberAnimation { target: lock; property: "shakeX"; to: 12; duration: 45 }
        NumberAnimation { target: lock; property: "shakeX"; to: -8; duration: 45 }
        NumberAnimation { target: lock; property: "shakeX"; to: 8; duration: 45 }
        NumberAnimation { target: lock; property: "shakeX"; to: 0; duration: 45 }
    }

    NumberAnimation {
        id: fadeOutAnim
        target: rootContainer; property: "opacity"
        to: 0.0; duration: 280
        onFinished: Qt.quit()
    }

    Component.onCompleted: { themeProc.running = true; passInp.forceActiveFocus() }

    Item {
        id: rootContainer
        anchors.fill: parent

        // 1. Живой 60 FPS холст неба WINDOSE
        Canvas {
            id: skyCanvas
            anchors.fill: parent
            onPaint: {
                const c = getContext("2d")
                const w = width, h = height, t = lock.tSec
                const grad = c.createLinearGradient(0, 0, 0, h)
                grad.addColorStop(0, lock.skyTop)
                grad.addColorStop(1, lock.skyBot)
                c.fillStyle = grad
                c.fillRect(0, 0, w, h)

                // Луна с пульсирующим ореолом
                const mx = w * 0.82, my = h * 0.18
                const glowR = 54 + Math.sin(t * 2.2) * 6
                c.fillStyle = lock.isLight ? "rgba(255,255,255,0.45)" : "rgba(255,116,198,0.18)"
                c.beginPath(); c.arc(mx, my, glowR, 0, Math.PI * 2); c.fill()
                c.fillStyle = lock.isLight ? "#fff9d6" : "#ffe6f7"
                c.beginPath(); c.arc(mx, my, 30, 0, Math.PI * 2); c.fill()

                // Мерцающие звёзды (60 FPS)
                for (let i = 0; i < 42; i++) {
                    const sx = ((i * 197) % w)
                    const sy = ((i * 89) % (h * 0.72))
                    const alpha = 0.35 + 0.65 * Math.abs(Math.sin(t * (1.5 + (i % 4) * 0.5) + i))
                    c.fillStyle = i % 3 === 0 ? "rgba(114,236,255," + alpha + ")" : "rgba(255,180,230," + alpha + ")"
                    const sz = (i % 5 === 0) ? 4 : 2
                    c.fillRect(sx, sy, sz, sz)
                }

                // Падающий метеор каждые 4.5 секунды
                const mCycle = t % 4.5
                if (mCycle < 1.1) {
                    const p = mCycle / 1.1
                    const startX = w * 0.72 - p * 460
                    const startY = h * 0.08 + p * 240
                    c.strokeStyle = "rgba(114, 236, 255, " + (1.0 - p) + ")"
                    c.lineWidth = 3
                    c.beginPath()
                    c.moveTo(startX, startY)
                    c.lineTo(startX + 75, startY - 38)
                    c.stroke()
                }

                // Плавные плывущие 8-битные облака
                for (let k = 0; k < 5; k++) {
                    const speed = 18 + k * 6
                    const cw = 210 + (k % 3) * 60
                    const cx = ((k * 380 + t * speed) % (w + cw)) - cw
                    const cy = h * (0.66 + (k % 3) * 0.08)
                    c.fillStyle = lock.isLight ? "rgba(255,255,255,0.85)" : "rgba(62,30,104,0.72)"
                    c.fillRect(cx, cy, cw, 26)
                    c.fillRect(cx + 26, cy - 14, cw - 52, 16)
                    c.fillStyle = lock.acc
                    c.fillRect(cx + 26, cy - 14, cw - 52, 3)
                }
            }
        }

        // 2. Верхняя живая строка BIOS
        Text {
            anchors { top: parent.top; topMargin: 28; horizontalCenter: parent.horizontalCenter }
            text: "[ over // DOSE v2.0 K-Yo!(Beta) ]  ✦  60FPS LIVE_BOOT  ✦  STREAM: STANDBY"
            color: lock.acc2
            font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
        }

        // 3. Крупные часы и дата
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter; verticalCenterOffset: -155 }
            spacing: 4
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: lock.clockStr
                color: lock.acc
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 82 }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: lock.dateStr + "  ♡  ДОБРО ПОЖАЛОВАТЬ В ПОТОК"
                color: lock.txt
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
            }
        }

        // 4. Карточка входа WINDOSE OS
        Rectangle {
            id: loginCard
            width: 360; height: 248
            anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter; verticalCenterOffset: 65 }
            transform: Translate { x: lock.shakeX }
            color: lock.cardBg; border.color: lock.acc; border.width: 2

            // Заголовок окна
            Rectangle {
                x: 2; y: 2; width: parent.width - 4; height: 24; color: lock.hdrBg
                Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "🔐 WINDOSE_BOOT.EXE // Вход в систему"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            }

            // Аватар ayanami
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter; y: 36
                width: 84; height: 84; color: lock.hdrBg; border.color: lock.acc; border.width: 2; clip: true
                Image { anchors.fill: parent; source: "file://" + lock.home + "/.config/windose-profile/avatar.png"; fillMode: Image.PreserveAspectCrop }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter; y: 126
                text: "🎀 " + lock.user + " // ADMIN_SESSION"
                color: lock.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
            }

            // Поле пароля
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter; y: 152
                width: 300; height: 38
color: lock.isLight ? "#ffffff" : "#120722"
border.color: lock.isError ? "#ff3e7f" : lock.acc; border.width: 2
Text {
anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
text: lock.isEn ? "Enter password and press Enter..." : "Введи пароль и нажми Enter..."
color: "#9d7bb8"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
visible: passInp.text === ""
}
TextInput {
id: passInp
anchors { fill: parent; leftMargin: 12; rightMargin: 12; topMargin: 9; bottomMargin: 9 }
echoMode: TextInput.Password
passwordCharacter: "♥"
color: lock.acc2
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
Keys.onReturnPressed: lock.tryUnlock()
Keys.onEnterPressed: lock.tryUnlock()
}
}
// Статус / сообщение об ошибке
Text {
anchors.horizontalCenter: parent.horizontalCenter; y: 202
text: lock.statusMsg
color: lock.isError ? "#ff3e7f" : lock.acc2
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
}
}
}
}
