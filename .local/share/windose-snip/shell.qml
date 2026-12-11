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

    property string mode: "region"
    property bool ready: false
    property bool dragging: false
    property bool moreOpen: false
    property real startX: 0
    property real startY: 0
    property real selX: 0
    property real selY: 0
    property real selW: 0
    property real selH: 0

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
        onExited: Qt.quit()
    }

    function runAction(cmd) {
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

        Image {
            id: bgImg
            anchors.fill: parent
            visible: win.ready
            fillMode: Image.Stretch
        }

        // Тёмная виньетка вокруг выделения
        Rectangle { x: 0; y: 0; width: parent.width; height: win.selY; color: "#a610061e"; visible: win.ready }
        Rectangle { x: 0; y: win.selY + win.selH; width: parent.width; height: Math.max(0, parent.height - win.selY - win.selH); color: "#a610061e"; visible: win.ready }
        Rectangle { x: 0; y: win.selY; width: win.selX; height: win.selH; color: "#a610061e"; visible: win.ready }
        Rectangle { x: win.selX + win.selW; y: win.selY; width: Math.max(0, parent.width - win.selX - win.selW); height: win.selH; color: "#a610061e"; visible: win.ready }

        // Рамка выделения с угловыми прицелами WINDOSE
        Item {
            visible: win.ready && win.selW > 4 && win.selH > 4
            x: win.selX; y: win.selY; width: win.selW; height: win.selH

            Rectangle { anchors.fill: parent; color: "transparent"; border.color: "#66f498cc"; border.width: 1 }

            // Угловые скобки
            Rectangle { x: -1; y: -1; width: 14; height: 2; color: "#fff0f8" }
            Rectangle { x: -1; y: -1; width: 2; height: 14; color: "#fff0f8" }
            Rectangle { x: parent.width - 13; y: -1; width: 14; height: 2; color: "#fff0f8" }
            Rectangle { x: parent.width - 1; y: -1; width: 2; height: 14; color: "#fff0f8" }
            Rectangle { x: -1; y: parent.height - 1; width: 14; height: 2; color: "#fff0f8" }
            Rectangle { x: -1; y: parent.height - 13; width: 2; height: 14; color: "#fff0f8" }
            Rectangle { x: parent.width - 13; y: parent.height - 1; width: 14; height: 2; color: "#fff0f8" }
            Rectangle { x: parent.width - 1; y: parent.height - 13; width: 2; height: 14; color: "#fff0f8" }

            // Маленький индикатор размера в нижнем правом углу рамки
            Rectangle {
                anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
                width: dimTxt.width + 10; height: 18; color: "#cc1a0d2e"; border.color: "#88f498cc"; border.width: 1
                Text { id: dimTxt; anchors.centerIn: parent; text: Math.round(win.selW) + "×" + Math.round(win.selH); color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 } }
            }
        }

        // Выделение мышью
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.CrossCursor
            onPressed: (mouse) => {
                if (win.mode !== "region") return
                win.dragging = true
                win.moreOpen = false
                win.startX = mouse.x; win.startY = mouse.y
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

        // Верхняя компактная шапка режимов
        Rectangle {
            visible: win.ready
            anchors { top: parent.top; topMargin: 14; horizontalCenter: parent.horizontalCenter }
            width: 296; height: 36
            color: "#ee1a0d2e"; border.color: "#f498cc"; border.width: 1

            Row {
                anchors.centerIn: parent; spacing: 6
                Rectangle {
                    width: 96; height: 26; color: win.mode === "region" ? "#f498cc" : "transparent"
                    Text { anchors.centerIn: parent; text: "✂ Область"; color: win.mode === "region" ? "#140824" : "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.mode = "region"; win.selW = 0; win.selH = 0 } }
                }
                Rectangle {
                    width: 112; height: 26; color: win.mode === "screen" ? "#f498cc" : "transparent"
                    Text { anchors.centerIn: parent; text: "🖥 Весь экран"; color: win.mode === "screen" ? "#140824" : "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.mode = "screen"; win.selX = 0; win.selY = 0; win.selW = win.width; win.selH = win.height } }
                }
                Rectangle {
                    width: 28; height: 26; color: "#3d1635"
                    Text { anchors.centerIn: parent; text: "✕"; color: "#ff9ec7"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                }
            }
        }

        // ПЛАВАЮЩАЯ ПАНЕЛЬ ДЕЙСТВИЙ ПРЯМО У ВЫДЕЛЕННОЙ РАМКИ
        Item {
            id: floatDock
            visible: win.ready && !win.dragging && win.selW > 12 && win.selH > 12
            width: barBox.width
            height: barBox.height
            x: Math.max(12, Math.min(parent.width - width - 12, win.selX + (win.selW - width) / 2))
            y: (win.selY > 64) ? (win.selY - height - 10) : Math.min(parent.height - height - 12, win.selY + win.selH + 10)

            Rectangle {
                id: barBox
                width: actionRow.width + 14; height: 38
                color: "#f2180c2b"; border.color: "#f498cc"; border.width: 2

                Row {
                    id: actionRow
                    anchors.centerIn: parent; spacing: 6

                    // 1. Копировать картинку (акцентная кнопка)
                    Rectangle {
                        width: 152; height: 26; color: "#f498cc"
                        Text { anchors.centerIn: parent; text: "🖼 Копировать"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && wl-copy < "${win.tmpCrop}" && notify-send "SNIP.EXE" "Картинка в буфере ♡"`) }
                    }

                    // 2. Текст (OCR)
                    Rectangle {
                        width: 96; height: 26; color: "#281445"; border.color: "#6b3fa0"; border.width: 1
                        Text { anchors.centerIn: parent; text: "🔤 Текст"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && tesseract "${win.tmpCrop}" stdout -l rus+eng --oem 1 -c preserve_interword_spaces=1 2>/dev/null | wl-copy && notify-send "SNIP.EXE [OCR]" "Текст скопирован ♡"`) }
                    }

                    // 3. Сохранить
                    Rectangle {
                        width: 106; height: 26; color: "#281445"; border.color: "#6b3fa0"; border.width: 1
                        Text { anchors.centerIn: parent; text: "💾 Сохранить"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && out="$HOME/Pictures/Screenshots/WINDOSE_$(date +%Y-%m-%d_%H-%M-%S).png" && cp "${win.tmpCrop}" "$out" && wl-copy < "$out" && notify-send "SNIP.EXE" "Сохранено: $(basename "$out")"`) }
                    }

                    // 4. + Ещё (поиск по картинке / перевод)
                    Rectangle {
                        width: 64; height: 26; color: win.moreOpen ? "#3e1f6b" : "transparent"; border.color: "#6b3fa0"; border.width: 1
Text { anchors.centerIn: parent; text: "+ Ещё"; color: "#f498cc"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.moreOpen = !win.moreOpen }
}
}
}
// Выпадающее меню "+ Ещё"
Rectangle {
visible: win.moreOpen
anchors { right: barBox.right; top: barBox.bottom; topMargin: 4 }
width: 210; height: 66
color: "#f5180c2b"; border.color: "#f498cc"; border.width: 1
Column {
anchors { fill: parent; margins: 5 } spacing: 4
Rectangle {
width: parent.width; height: 26; color: "#281445"
Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "🔍 Поиск в Google Lens"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: win.runAction(${win.cropCmd()} && wl-copy < "${win.tmpCrop}" && xdg-open "https://google.com" >/dev/null 2>&1 & notify-send "SNIP.EXE" "Картинка в буфере — вставь (Ctrl+V) в Google Lens")
}
}
Rectangle {
width: parent.width; height: 26; color: "#281445"
Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "🌐 Перевести текст (Яндекс)"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
MouseArea {
anchors.fill: parent; cursorShape: Qt.PointingHandCursor
onClicked: win.runAction(${win.cropCmd()} && txt=$(tesseract "${win.tmpCrop}" stdout -l eng+rus+jpn --oem 1 2>/dev/null | python3 -c "import sys,urllib.parse; print(urllib.parse.quote(sys.stdin.read().strip()))") && xdg-open "https://yandex.ru" >/dev/null 2>&1 &)
}
}
}
}
}
}
}
