import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string hoverSfx: home + "/.local/share/ocr-overlay/hover.wav"
    readonly property string openSfx: home + "/.local/share/ocr-overlay/clip-open.wav"

    property string theme: "dark"
    readonly property bool isLight: theme === "light"
    readonly property color bgMain: isLight ? "#f8f0ff" : (theme === "dusk" ? "#1b1f3b" : "#1e1230")
    readonly property color bgPanel: isLight ? "#efe2fa" : (theme === "dusk" ? "#14172e" : "#160d24")
    readonly property color bgCard: isLight ? "#ffffff" : (theme === "dusk" ? "#25294a" : "#27183d")
    readonly property color borderCol: isLight ? "#7e57c2" : (theme === "dusk" ? "#4b3b6b" : "#4a2a75")
    readonly property color accentCol: theme === "dusk" ? "#d88c9a" : "#ff3b8d"
    readonly property color textMain: isLight ? "#2b1252" : (theme === "dusk" ? "#f2d0a9" : "#f5ecff")
    readonly property color textSub: isLight ? "#6c489c" : (theme === "dusk" ? "#8ecae6" : "#b388ff")

    property var allApps: []
    property var filteredApps: []
    property int selIdx: 0
    readonly property var curApp: (filteredApps.length > 0 && selIdx >= 0 && selIdx < filteredApps.length) ? filteredApps[selIdx] : null

    Component.onCompleted: {
        Quickshell.execDetached([home + "/.local/bin/windose-sfx", "open"])
        readTheme.running = true
        scanApps.running = true
        searchInput.forceActiveFocus()
    }

    Process {
        id: readTheme
        command: ["sh", "-c", "[ -f ~/.config/windose-theme ] && cat ~/.config/windose-theme || echo dark"]
        stdout: StdioCollector {
            onStreamFinished: win.theme = text.trim() || "dark"
        }
    }

    // Сканируем все установленные .desktop файлы
    Process {
        id: scanApps
        command: ["python3", "-c", "import os, glob, json, configparser\napps = {}\ndirs = ['/usr/share/applications', os.path.expanduser('~/.local/share/applications')]\nfor d in dirs:\n    for f in glob.glob(os.path.join(d, '*.desktop')):\n        cp = configparser.ConfigParser(interpolation=None)\n        try:\n            cp.read(f, encoding='utf-8')\n            if 'Desktop Entry' not in cp: continue\n            de = cp['Desktop Entry']\n            if de.get('NoDisplay', '').lower() == 'true' or de.get('Hidden', '').lower() == 'true': continue\n            if de.get('Type', 'Application') != 'Application': continue\n            name = de.get('Name[ru]') or de.get('Name')\n            exec_cmd = de.get('Exec', '')\n            if not name or not exec_cmd: continue\n            for code in ['%f','%F','%u','%U','%d','%D','%n','%N','%i','%c','%k','%v','%m']:\n                exec_cmd = exec_cmd.replace(code, '')\n            exec_cmd = exec_cmd.strip()\n            cat = (de.get('Categories', 'App').split(';')[0] or 'App').strip()\n            desc = de.get('Comment[ru]') or de.get('Comment') or ('Приложение (' + cat + ')')\n            icon = de.get('Icon', 'application-x-executable')\n            apps[name.lower()] = {'name': name, 'exec': exec_cmd, 'icon': icon, 'cat': cat, 'desc': desc}\n        except Exception: pass\nres = sorted(apps.values(), key=lambda x: x['name'].lower())\nprint(json.dumps(res, ensure_ascii=False))"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    win.allApps = JSON.parse(text)
                    win.applyFilter()
                } catch (e) {}
            }
        }
    }

    function applyFilter() {
        const q = searchInput.text.trim().toLowerCase()
        if (!q) {
            filteredApps = allApps
        } else {
            filteredApps = allApps.filter(a => a.name.toLowerCase().includes(q) || a.cat.toLowerCase().includes(q) || a.desc.toLowerCase().includes(q))
        }
        selIdx = 0
        appList.positionViewAtBeginning()
    }

    function launchSelected() {
        if (!curApp) return
        Quickshell.execDetached([home + "/.local/bin/windose-sfx", "hover"])
        Quickshell.execDetached(["setsid", "-f", "sh", "-c", curApp.exec])
        Qt.quit()
    }

    function moveSel(delta) {
        if (filteredApps.length === 0) return
        selIdx = Math.max(0, Math.min(filteredApps.length - 1, selIdx + delta))
        appList.positionViewAtIndex(selIdx, ListView.Contain)
        Quickshell.execDetached([home + "/.local/bin/windose-sfx", "hover"])
    }

    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }
    Shortcut { sequence: "Up"; onActivated: win.moveSel(-1) }
    Shortcut { sequence: "Down"; onActivated: win.moveSel(1) }
    Shortcut { sequence: "Return"; onActivated: win.launchSelected() }

    // Затемнение фона
    Rectangle { anchors.fill: parent; color: "#0c0417"; opacity: 0.45 }
    MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

    // Главное окно лаунчера (680x440)
    Item {
        width: 680; height: 440
        anchors.centerIn: parent

        Rectangle { x: 8; y: 8; width: 680; height: 440; color: "#0c0417"; opacity: 0.75 }
        Rectangle {
            anchors.fill: parent
            color: win.bgMain
            border.color: win.accentCol
            border.width: 2

            // Верхняя полоса шапки
            Rectangle { x: 2; y: 2; width: parent.width - 4; height: 4; color: win.accentCol }

            // Строка поиска (What to open?)
            Rectangle {
                id: searchBox
                x: 12; y: 14; width: parent.width - 24; height: 46
                color: win.bgPanel
                border.color: win.accentCol
                border.width: 2

                // Пиксельная лупа слева
                Canvas {
                    x: 14; y: 11; width: 24; height: 24
                    onPaint: {
                        const c = getContext("2d")
                        c.clearRect(0, 0, 24, 24)
                        c.fillStyle = "#ff74c6"
                        c.fillRect(4, 2, 10, 2); c.fillRect(4, 14, 10, 2)
                        c.fillRect(2, 4, 2, 10); c.fillRect(14, 4, 2, 10)
                        c.fillStyle = "#72ecff"
                        c.fillRect(5, 5, 4, 4)
                        c.fillStyle = "#b388ff"
                        c.fillRect(14, 14, 3, 3); c.fillRect(17, 17, 3, 3); c.fillRect(20, 20, 3, 3)
                    }
                }

                TextInput {
                    id: searchInput
                    anchors { left: parent.left; leftMargin: 48; right: countBadge.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    color: win.textMain
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 16 }
                    onTextChanged: win.applyFilter()

                    Text {
                        visible: !searchInput.text
                        anchors.verticalCenter: parent.verticalCenter
                        text: "What to open?"
                        color: win.textSub
                        opacity: 0.7
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                    }
                }

                // Бейдж счётчика программ справа
                Rectangle {
                    id: countBadge
                    anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    width: countTxt.implicitWidth + 16; height: 24
                    color: win.bgCard
                    border.color: win.borderCol; border.width: 1
                    Text {
                        id: countTxt; anchors.centerIn: parent
                        text: "Apps " + win.filteredApps.length
                        color: win.textSub
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                    }
                }
            }

            // Левая колонка: список приложений
            Rectangle {
                x: 12; y: 68; width: 356; height: 326
                color: win.bgPanel
                border.color: win.borderCol; border.width: 1
                clip: true

                ListView {
                    id: appList
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 3
                    model: win.filteredApps
                    delegate: Rectangle {
                        readonly property bool isSel: index === win.selIdx
                        width: appList.width; height: 32
                        color: isSel ? win.accentCol : (rowMa.containsMouse ? win.bgCard : "transparent")

                        Row {
                            anchors { left: parent.left; leftMargin: 8; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                            spacing: 8

                            Text {
                                visible: isSel
                                text: "▸"
                                color: "#140824"
                                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
                            }

                            Image {
                                width: 18; height: 18
                                anchors.verticalCenter: parent.verticalCenter
                                source: "image://icon/" + modelData.icon
                                smooth: true
                            }

                            Text {
                                width: parent.width - (isSel ? 44 : 28)
elide: Text.ElideRight
text: modelData.name
color: isSel ? "#140824" : win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: isSel; pixelSize: 11 }
}
}
MouseArea {
id: rowMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onEntered: {
if (win.selIdx !== index) {
win.selIdx = index
Quickshell.execDetached([win.home + "/.local/bin/windose-sfx", "hover"])
}
}
onClicked: win.launchSelected()
}
}
}
}
// Правая колонка: карточка выбранной программы
Rectangle {
x: 376; y: 68; width: 292; height: 326
color: win.bgPanel
border.color: win.borderCol; border.width: 1
Column {
visible: win.curApp !== null
anchors { top: parent.top; topMargin: 28; left: parent.left; leftMargin: 20; right: parent.right; rightMargin: 20 }
spacing: 12
// Крупная иконка в рамке
Rectangle {
anchors.horizontalCenter: parent.horizontalCenter
width: 68; height: 68
color: win.bgCard
border.color: win.accentCol; border.width: 2
Image {
anchors.centerIn: parent
width: 46; height: 46
source: win.curApp ? ("image://icon/" + win.curApp.icon) : ""
smooth: true
}
}
Text {
width: parent.width
horizontalAlignment: Text.AlignHCenter
elide: Text.ElideRight
text: win.curApp ? win.curApp.name : ""
color: win.textMain
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 15 }
}
Text {
width: parent.width
horizontalAlignment: Text.AlignHCenter
wrapMode: Text.WordWrap
maximumLineCount: 3
elide: Text.ElideRight
text: win.curApp ? win.curApp.desc : ""
color: win.textSub
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
}
// Бейдж категории
Rectangle {
anchors.horizontalCenter: parent.horizontalCenter
width: catLbl.implicitWidth + 16; height: 22
color: win.bgCard
border.color: win.borderCol; border.width: 1
Text {
id: catLbl; anchors.centerIn: parent
text: win.curApp ? win.curApp.cat : ""
color: win.accentCol
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
}
}
}
Text {
visible: win.curApp !== null
anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 }
text: "Enter — открыть"
color: win.textSub
font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
}
}
// Нижняя строка подсказок по клавишам
Row {
anchors { left: parent.left; leftMargin: 14; bottom: parent.bottom; bottomMargin: 12 }
spacing: 16
Text { text: "↑↓ выбор"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
Text { text: "Enter открыть"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
Text { text: "Esc закрыть"; color: win.textSub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 } }
}
}
}
}
