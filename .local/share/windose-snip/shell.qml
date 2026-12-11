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

    readonly property string tmpFull: "/tmp/windose-snip-full.png"
    readonly property string tmpCrop: "/tmp/windose-snip-crop.png"

    property string theme: "dark"
    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    // Палитра WINDOSE под текущую тему
    readonly property color wBg: isLight ? "#fff5fc" : (isDusk ? "#24163b" : "#180b2b")
    readonly property color wHeader: isLight ? "#ff88c8" : (isDusk ? "#6e3fa3" : "#441d75")
    readonly property color wBtn: isLight ? "#ffe3f4" : (isDusk ? "#382259" : "#2a144a")
    readonly property color wAccent: isLight ? "#ff5eb5" : (isDusk ? "#f79ad3" : "#f498cc")
    readonly property color wBorder: isLight ? "#4d1d66" : "#f498cc"
    readonly property color wText: isLight ? "#36124d" : "#fff0f8"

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
        id: themeProc
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark"]
        stdout: SplitParser { onRead: (d) => win.theme = d.trim() }
    }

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

    Component.onCompleted: { themeProc.running = true; grabProc.running = true }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Qt.quit()

        Image { id: bgImg; anchors.fill: parent; visible: win.ready; fillMode: Image.Stretch }

        // Виньетка в оттенке WINDOSE
        Rectangle { x: 0; y: 0; width: parent.width; height: win.selY; color: "#a8130624"; visible: win.ready }
        Rectangle { x: 0; y: win.selY + win.selH; width: parent.width; height: Math.max(0, parent.height - win.selY - win.selH); color: "#a8130624"; visible: win.ready }
        Rectangle { x: 0; y: win.selY; width: win.selX; height: win.selH; color: "#a8130624"; visible: win.ready }
        Rectangle { x: win.selX + win.selW; y: win.selY; width: Math.max(0, parent.width - win.selX - win.selW); height: win.selH; color: "#a8130624"; visible: win.ready }

        // Пиксельная рамка выделения NGO с угловыми прицелами и сердечком
        Item {
            visible: win.ready && win.selW > 4 && win.selH > 4
            x: win.selX; y: win.selY; width: win.selW; height: win.selH

            Rectangle { anchors.fill: parent; color: "transparent"; border.color: win.wAccent; border.width: 2 }

            // Угловые квадратные маркеры 6×6 в духе пиксельного редактора NGO
            Rectangle { x: -3; y: -3; width: 6; height: 6; color: "#ffffff"; border.color: "#36124d"; border.width: 1 }
            Rectangle { x: parent.width - 3; y: -3; width: 6; height: 6; color: "#ffffff"; border.color: "#36124d"; border.width: 1 }
            Rectangle { x: -3; y: parent.height - 3; width: 6; height: 6; color: "#ffffff"; border.color: "#36124d"; border.width: 1 }
            Rectangle { x: parent.width - 3; y: parent.height - 3; width: 6; height: 6; color: "#ffffff"; border.color: "#36124d"; border.width: 1 }

            // Бейдж размеров ♡ Ш×В
            Rectangle {
                anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
                width: dimTxt.width + 14; height: 20
                color: win.wBg; border.color: win.wBorder; border.width: 1
                Text { id: dimTxt; anchors.centerIn: parent; text: "♡ " + Math.round(win.selW) + "×" + Math.round(win.selH); color: win.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 9 } }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.CrossCursor
            onPressed: (mouse) => {
                if (win.mode !== "region") return
                win.dragging = true; win.moreOpen = false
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

        // Верхнее окошко WINDOSE: [ ✂ SNIP.EXE // over // DOSE ]
        Rectangle {
            visible: win.ready
            anchors { top: parent.top; topMargin: 12; horizontalCenter: parent.horizontalCenter }
            width: 316; height: 58
            color: win.wBg; border.color: win.wBorder; border.width: 2

            // Полоска заголовка окна WINDOSE
            Rectangle {
                x: 2; y: 2; width: parent.width - 4; height: 20; color: win.wHeader
                Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: "✂ SNIP.EXE // over // DOSE"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Rectangle {
                    anchors { right: parent.right; rightMargin: 3; verticalCenter: parent.verticalCenter }
                    width: 15; height: 15; color: "#ff5c8a"; border.color: "#36124d"; border.width: 1
                    Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                }
            }

            // Кнопки режимов с 3D-скосом WINDOSE
            Row {
                anchors { bottom: parent.bottom; bottomMargin: 6; horizontalCenter: parent.horizontalCenter }
                spacing: 8
                Rectangle {
                    width: 138; height: 24
                    color: win.mode === "region" ? win.wAccent : win.wBtn
                    border.color: win.wBorder; border.width: 1
                    Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#ffffff"; opacity: 0.7 }
                    Text { anchors.centerIn: parent; text: "✂ Область"; color: win.mode === "region" ? "#1c0830" : win.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.mode = "region"; win.selW = 0; win.selH = 0 } }
                }
                Rectangle {
                    width: 146; height: 24
                    color: win.mode === "screen" ? win.wAccent : win.wBtn
                    border.color: win.wBorder; border.width: 1
                    Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#ffffff"; opacity: 0.7 }
                    Text { anchors.centerIn: parent; text: "🖥 Весь экран"; color: win.mode === "screen" ? "#1c0830" : win.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.mode = "screen"; win.selX = 0; win.selY = 0; win.selW = win.width; win.selH = win.height } }
                }
            }
        }

        // ПЛАВАЮЩЕЕ ОКОШКО ДЕЙСТВИЙ NGO У ВЫДЕЛЕННОЙ ОБЛАСТИ
        Item {
            id: floatDock
            visible: win.ready && !win.dragging && win.selW > 12 && win.selH > 12
            width: barBox.width; height: barBox.height
            x: Math.max(12, Math.min(parent.width - width - 12, win.selX + (win.selW - width) / 2))
            y: (win.selY > 74) ? (win.selY - height - 10) : Math.min(parent.height - height - 12, win.selY + win.selH + 10)

            Rectangle {
                id: barBox
                width: actionRow.width + 14; height: 40
                color: win.wBg; border.color: win.wBorder; border.width: 2

                // Тонкая розовая полоска сверху панели в стиле WINDOSE
                Rectangle { x: 2; y: 2; width: parent.width - 4; height: 3; color: win.wHeader }

                Row {
                    id: actionRow
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 5 }
                    spacing: 6

                    Rectangle {
                        width: 136; height: 26; color: win.wAccent; border.color: win.wBorder; border.width: 1
                        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#ffffff"; opacity: 0.8 }
                        Text { anchors.centerIn: parent; text: "♡ Копировать"; color: "#1c0830"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && wl-copy < "${win.tmpCrop}" && notify-send "SNIP.EXE ♡" "Картинка скопирована в буфер!"`) }
                    }

                    Rectangle {
                        width: 92; height: 26; color: win.wBtn; border.color: win.wBorder; border.width: 1
                        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#ffffff"; opacity: 0.5 }
                        Text { anchors.centerIn: parent; text: "🔤 Текст"; color: win.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && tesseract "${win.tmpCrop}" stdout -l rus+eng --oem 1 -c preserve_interword_spaces=1 2>/dev/null | wl-copy && notify-send "SNIP.EXE [OCR] ♡" "Текст распознан в буфер!"`) }
                    }

                    Rectangle {
                        width: 106; height: 26; color: win.wBtn; border.color: win.wBorder; border.width: 1
                        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#ffffff"; opacity: 0.5 }
                        Text { anchors.centerIn: parent; text: "💾 Сохранить"; color: win.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && out="$HOME/Pictures/Screenshots/WINDOSE_$(date +%Y-%m-%d_%H-%M-%S).png" && cp "${win.tmpCrop}" "$out" && wl-copy < "$out" && notify-send "SNIP.EXE ♡" "Сохранено: $(basename "$out")"`) }
                    }

                    Rectangle {
                        width: 66; height: 26; color: win.moreOpen ? win.wHeader : win.wBtn; border.color: win.wBorder; border.width: 1
                        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: "#ffffff"; opacity: 0.5 }
                        Text { anchors.centerIn: parent; text: "+ Ещё"; color: win.moreOpen ? "#ffffff" : win.wAccent; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.moreOpen = !win.moreOpen }
                    }
                }
            }

            // Выпадающее ретро-меню "+ Ещё"
            Rectangle {
                visible: win.moreOpen
                anchors { right: barBox.right; top: barBox.bottom; topMargin: 4 }
                width: 230; height: 68
                color: win.wBg; border.color: win.wBorder; border.width: 2

                Column {
                    anchors { fill: parent; margins: 5 } spacing: 4
                    Rectangle {
                        width: parent.width; height: 26; color: win.wBtn; border.color: win.wBorder; border.width: 1
                        Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "🔍 Найти в Google Lens"; color: win.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && wl-copy < "${win.tmpCrop}" && xdg-open "https://google.com" >/dev/null 2>&1 & notify-send "SNIP.EXE ♡" "Картинка в буфере — жми Ctrl+V"`) }
                    }
                    Rectangle {
                        width: parent.width; height: 26; color: win.wBtn; border.color: win.wBorder; border.width: 1
                        Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "🌐 Перевести текст"; color: win.wText; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.runAction(`${win.cropCmd()} && txt=$(tesseract "${win.tmpCrop}" stdout -l eng+rus+jpn --oem 1 2>/dev/null | python3 -c "import sys,urllib.parse; print(urllib.parse.quote(sys.stdin.read().strip()))") && xdg-open "https://yandex.ru" >/dev/null 2>&1 &`) }
                    }
                }
            }
        }
    }
}
