import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "windose-snip"
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    readonly property string home: Quickshell.env("HOME")
    readonly property string tmpFull: "/tmp/windose-snip-full.png"
    readonly property string tmpCrop: "/tmp/windose-snip-crop.png"

    property string mode: "region" // region | window | screen
    property bool ready: false
    property bool dragging: false
    property real startX: 0
    property real startY: 0
    property real selX: 0
    property real selY: 0
    property real selW: 0
    property real selH: 0
    property string toast: ""

    // Предварительный снимок экрана до показа оверлея
    Process {
        id: grabProc
        command: ["grim", win.tmpFull]
        onExited: {
            bgImg.source = "file://" + win.tmpFull + "?t=" + Date.now()
            win.ready = true
        }
    }

    Process {
        id: actionProc
        property string postMsg: ""
        property bool quitAfter: true
        onExited: {
            if (quitAfter) Qt.quit()
            else win.toast = postMsg
        }
    }

    function runAction(cmd, msg, quitAfter) {
        actionProc.postMsg = msg
        actionProc.quitAfter = quitAfter
        actionProc.command = ["sh", "-c", cmd]
        actionProc.running = true
    }

    function cropCmd() {
        let x = Math.round(selX * Screen.devicePixelRatio)
        let y = Math.round(selY * Screen.devicePixelRatio)
        let w = Math.max(1, Math.round(selW * Screen.devicePixelRatio))
        let h = Math.max(1, Math.round(selH * Screen.devicePixelRatio))
        return `python3 -c "from PIL import Image; im=Image.open('${tmpFull}'); im.crop((${x},${y},${x+w},${y+h})).save('${tmpCrop}')"`
    }

    Component.onCompleted: grabProc.running = true

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Qt.quit()

        // Замороженный фон экрана
        Image {
            id: bgImg
            anchors.fill: parent
            visible: win.ready
            fillMode: Image.Stretch
        }

        // Тёмная маска вокруг выделенной области (4 прямоугольника)
        Rectangle { x: 0; y: 0; width: parent.width; height: win.selY; color: "#99120722"; visible: win.ready }
        Rectangle { x: 0; y: win.selY + win.selH; width: parent.width; height: Math.max(0, parent.height - win.selY - win.selH); color: "#99120722"; visible: win.ready }
        Rectangle { x: 0; y: win.selY; width: win.selX; height: win.selH; color: "#99120722"; visible: win.ready }
        Rectangle { x: win.selX + win.selW; y: win.selY; width: Math.max(0, parent.width - win.selX - win.selW); height: win.selH; color: "#99120722"; visible: win.ready }

        // Неоновая рамка выделения WINDOSE
        Rectangle {
            visible: win.ready && win.selW > 4 && win.selH > 4
            x: win.selX; y: win.selY; width: win.selW; height: win.selH
            color: "transparent"
            border.color: "#f498cc"
            border.width: 2

            // Бейдж размеров
            Rectangle {
                x: 0; y: -22; width: sizeTxt.width + 12; height: 20
                color: "#1a0d2e"; border.color: "#f498cc"; border.width: 1
                Text {
                    id: sizeTxt; anchors.centerIn: parent
                    text: Math.round(win.selW) + " × " + Math.round(win.selH)
                    color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                }
            }
        }

        // Выделение области мышкой
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.CrossCursor
            onPressed: (mouse) => {
                if (win.mode !== "region") return
                win.dragging = true
                win.startX = mouse.x
                win.startY = mouse.y
                win.selX = mouse.x; win.selY = mouse.y
                win.selW = 0; win.selH = 0
            }
            onPositionChanged: (mouse) => {
                if (!win.dragging) return
                win.selX = Math.min(win.startX, mouse.x)
                win.selY = Math.min(win.startY, mouse.y)
                win.selW = Math.abs(mouse.x - win.startX)
                win.selH = Math.abs(mouse.y - win.startY)
            }
            onReleased: win.dragging = false
        }

        // ВЕРХНЯЯ ПАНЕЛЬ РЕЖИМОВ (Область / Экран)
        Rectangle {
            anchors { top: parent.top; topMargin: 18; horizontalCenter: parent.horizontalCenter }
            width: 340; height: 42
            color: "#1a0d2e"; border.color: "#f498cc"; border.width: 2
            visible: win.ready

            Row {
                anchors.centerIn: parent; spacing: 8
                Rectangle {
                    width: 105; height: 30
                    color: win.mode === "region" ? "#f498cc" : "#261442"
                    Text { anchors.centerIn: parent; text: "✂ Область"; color: win.mode === "region" ? "#140824" : "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.mode = "region"; win.selW = 0; win.selH = 0 } }
                }
                Rectangle {
                    width: 125; height: 30
                    color: win.mode === "screen" ? "#f498cc" : "#261442"
                    Text { anchors.centerIn: parent; text: "🖥 Весь экран"; color: win.mode === "screen" ? "#140824" : "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            win.mode = "screen"
                            win.selX = 0; win.selY = 0
                            win.selW = win.width; win.selH = win.height
                        }
                    }
                }
                Rectangle {
                    width: 34; height: 30; color: "#3d1635"; border.color: "#ff6b9d"; border.width: 1
                    Text { anchors.centerIn: parent; text: "✕"; color: "#ff9ec7"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                }
            }
        }

        // НИЖНЯЯ ПАНЕЛЬ ИНСТРУМЕНТОВ (появляется после выделения)
        Rectangle {
            visible: win.ready && !win.dragging && win.selW > 8 && win.selH > 8
            anchors { bottom: parent.bottom; bottomMargin: 28; horizontalCenter: parent.horizontalCenter }
            width: 560; height: 46
            color: "#1a0d2e"; border.color: "#f498cc"; border.width: 2

            Row {
                anchors.centerIn: parent; spacing: 8

                // 1. Копировать картинку
                Rectangle {
                    width: 165; height: 32; color: "#f498cc"
                    Text { anchors.centerIn: parent; text: "📋 Копировать"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: win.runAction(`${win.cropCmd()} && wl-copy < "${win.tmpCrop}" && notify-send "SNIP.EXE" "Скриншот скопирован в буфер ♡"`, "", true)
                    }
                }

                // 2. Копировать весь текст (OCR)
                Rectangle {
                    width: 185; height: 32; color: "#261442"; border.color: "#f498cc"; border.width: 1
                    Text { anchors.centerIn: parent; text: "🔤 Скопировать текст"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: win.runAction(`${win.cropCmd()} && tesseract "${win.tmpCrop}" stdout -l rus+eng --oem 1 -c preserve_interword_spaces=1 2>/dev/null | wl-copy && notify-send "SNIP.EXE [OCR]" "Текст распознан в буфер ♡"`, "", true)
                    }
                }

                // 3. Сохранить в файл
                Rectangle {
                    width: 165; height: 32; color: "#261442"; border.color: "#f498cc"; border.width: 1
                    Text { anchors.centerIn: parent; text: "💾 Сохранить"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: win.runAction(`${win.cropCmd()} && out="$HOME/Pictures/Screenshots/WINDOSE_$(date +%Y-%m-%d_%H-%M-%S).png" && cp "${win.tmpCrop}" "$out" && wl-copy < "$out" && notify-send "SNIP.EXE" "Сохранено: $(basename "$out")"`, "", true)
                    }
                }
            }
        }
    }
}
