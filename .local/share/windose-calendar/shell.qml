import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: cal
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-calendar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region { item: card }

    readonly property string home: Quickshell.env("HOME") || ""
    property string theme: "dark"
    property string lang: "ru"
    readonly property bool isEn: lang === "en"

    property int viewYear: (new Date()).getFullYear()
    property int viewMonth: (new Date()).getMonth() // 0..11
    property string selectedKey: fmtDate(new Date())
    property var events: ({}) // { "2026-12-31": "Новый год ♡" }

    readonly property bool isLight: theme === "light"
    readonly property bool isDusk: theme === "dusk"

    readonly property color bg: isLight ? "#fff5fc" : (isDusk ? "#24123b" : "#180b2b")
    readonly property color itemBg: isLight ? "#ffe8f6" : (isDusk ? "#321a52" : "#22103d")
    readonly property color hdr: isLight ? "#ff74c6" : (isDusk ? "#6b329c" : "#3d186e")
    readonly property color acc: isLight ? "#ff3ea5" : (isDusk ? "#ff94c8" : "#ff74c6")
    readonly property color acc2: isLight ? "#8a4fff" : (isDusk ? "#ffc478" : "#72ecff")
    readonly property color txt: isLight ? "#36124d" : "#fff0f8"
    readonly property color sub: isLight ? "#7a4499" : "#b896d4"

    function fmtDate(d) {
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0")
    }

    function makeKey(y, m, day) {
        return y + "-" + String(m + 1).padStart(2, "0") + "-" + String(day).padStart(2, "0")
    }

    function monthTitle(y, m) {
        let names = isEn ? ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"] : ["Январь", "Февраль", "Март", "Апрель", "Май", "Июнь", "Июль", "Август", "Сентябрь", "Октябрь", "Ноябрь", "Декабрь"]
        return names[m] + " " + y
    }

    function prevMonth() {
        if (viewMonth === 0) { viewMonth = 11; viewYear -= 1 }
        else viewMonth -= 1
    }

    function nextMonth() {
        if (viewMonth === 11) { viewMonth = 0; viewYear += 1 }
        else viewMonth += 1
    }

    function goToday() {
        let now = new Date()
        viewYear = now.getFullYear()
        viewMonth = now.getMonth()
        selectDay(fmtDate(now))
    }

    function selectDay(k) {
        selectedKey = k
        noteInp.text = events[k] || ""
    }

    function saveEventsToDisk() {
        let jsonStr = JSON.stringify(events)
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" > ~/.config/overdose-calendar.json", "sh", jsonStr])
    }

    function setHoliday(textVal) {
        let copy = Object.assign({}, events)
        let clean = textVal.trim()
        if (clean === "") delete copy[selectedKey]
        else copy[selectedKey] = clean
        events = copy
        saveEventsToDisk()
    }

    Process {
        id: loadProc
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\"; echo '---'; [ -f ~/.config/overdose-calendar.json ] && cat ~/.config/overdose-calendar.json || echo '{\"2026-12-31\":\"Новый год ♡\",\"2026-01-01\":\"Новогодние каникулы ✨\"}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let idx = text.indexOf("\n---\n")
                if (idx !== -1) {
                    let headParts = text.slice(0, idx).trim().split("|"); cal.theme = headParts[0] || "dark"; if (headParts[1]) cal.lang = headParts[1]
                    try { cal.events = JSON.parse(text.slice(idx + 5).trim()) } catch (e) { cal.events = {} }
                    noteInp.text = cal.events[cal.selectedKey] || ""
                }
            }
        }
    }

        Process {
        id: liveThemePoll
        command: ["sh", "-c", "echo \"$(cat ~/.config/windose-theme 2>/dev/null || echo dark)|$($HOME/.local/bin/windose-lang get)\""]
        stdout: StdioCollector { onStreamFinished: { let sp = text.trim().split("|"); if (sp[0] && cal.theme !== sp[0]) cal.theme = sp[0]; if (sp[1]) cal.lang = sp[1] } }
    }
    Timer { interval: 600; running: true; repeat: true; onTriggered: { if (!liveThemePoll.running) liveThemePoll.running = true } }

    Component.onCompleted: loadProc.running = true

    // Вылетает прямо над часами в правом нижнем углу
    Rectangle {
        id: card
        x: Math.max(20, cal.width - width - 38)
        y: Math.max(40, cal.height - height - 46)
        width: 344; height: 382
        color: cal.bg; border.color: cal.acc; border.width: 2

        // Шапка
        Rectangle {
            x: 2; y: 2; width: parent.width - 4; height: 24; color: cal.hdr
            Text { anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: cal.isEn ? "📅 CALENDAR // HOLIDAYS" : "📅 CALENDAR // ПРАЗДНИКИ"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            Rectangle {
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                width: 16; height: 16; color: "#ff5c8a"
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
            }
        }

        // Навигация по месяцам
        Item {
            x: 12; y: 32; width: parent.width - 24; height: 26
            Row {
                spacing: 6; anchors.verticalCenter: parent.verticalCenter
                Rectangle { width: 24; height: 22; color: cal.itemBg; border.color: cal.acc; border.width: 1; Text { anchors.centerIn: parent; text: "◀"; color: cal.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: cal.prevMonth() } }
                Text { width: 138; horizontalAlignment: Text.AlignHCenter; anchors.verticalCenter: parent.verticalCenter; text: cal.monthTitle(cal.viewYear, cal.viewMonth); color: cal.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 } }
                Rectangle { width: 24; height: 22; color: cal.itemBg; border.color: cal.acc; border.width: 1; Text { anchors.centerIn: parent; text: "▶"; color: cal.acc; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: cal.nextMonth() } }
            }
            Rectangle {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                width: 74; height: 22; color: cal.itemBg; border.color: cal.acc2; border.width: 1
                Text { anchors.centerIn: parent; text: cal.isEn ? "Today" : "Сегодня"; color: cal.acc2; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: cal.goToday() }
            }
        }

        // Дни недели (Пн..Вс)
        Row {
            x: 12; y: 64; spacing: 4
            Repeater {
                model: cal.isEn ? ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"] : ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
                Rectangle {
                    width: 42; height: 20; color: "transparent"
                    Text { anchors.centerIn: parent; text: modelData; color: index >= 5 ? cal.acc : cal.sub; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                }
            }
        }

        // Сетка дней месяца (42 ячейки)
        Grid {
            x: 12; y: 86; columns: 7; spacing: 4
            Repeater {
                model: 42
                Rectangle {
                    readonly property int firstDow: {
                        let d = new Date(cal.viewYear, cal.viewMonth, 1).getDay()
                        return d === 0 ? 6 : d - 1 // Пн = 0 .. Вс = 6
                    }
                    readonly property int daysInMonth: new Date(cal.viewYear, cal.viewMonth + 1, 0).getDate()
                    readonly property int dayNum: index - firstDow + 1
                    readonly property bool valid: dayNum >= 1 && dayNum <= daysInMonth
                    readonly property string dKey: valid ? cal.makeKey(cal.viewYear, cal.viewMonth, dayNum) : ""
                    readonly property bool isHoliday: valid && cal.events[dKey] !== undefined && cal.events[dKey] !== ""
                    readonly property bool isSelected: valid && dKey === cal.selectedKey
                    readonly property bool isToday: valid && dKey === cal.fmtDate(new Date())

                    width: 42; height: 28
                    visible: valid
                    // Розовенькая подсветка для праздников!
                    color: isHoliday ? "#ff4da6" : (isSelected ? cal.hdr : cal.itemBg)
                    border.color: isSelected ? "#ffffff" : (isToday ? cal.acc2 : (isHoliday ? "#ffb3d9" : cal.hdr))
                    border.width: isSelected || isToday ? 2 : 1

                    Text {
                        anchors.centerIn: parent
                        text: isHoliday ? (dayNum + "♥") : String(dayNum)
                        color: isHoliday ? "#140824" : (isToday ? cal.acc2 : cal.txt)
                        font { family: "JetBrainsMono Nerd Font"; bold: isHoliday || isToday || isSelected; pixelSize: 10 }
                    }

                    MouseArea {
                        anchors.fill: parent; enabled: valid; cursorShape: Qt.PointingHandCursor
                        onClicked: { cal.selectDay(dKey); noteInp.forceActiveFocus() }
                    }
                }
            }
        }

        // Редактор праздника/события для выбранного дня
        Rectangle {
            x: 12; y: 278; width: parent.width - 24; height: 92
            color: cal.itemBg; border.color: cal.acc; border.width: 1

            Text {
                x: 10; y: 7
                text: (cal.isEn ? "🎀 Date: " : "🎀 Дата: ") + cal.selectedKey + (cal.events[cal.selectedKey] ? (cal.isEn ? "  (Holiday ♥)" : "  (Праздник ♥)") : (cal.isEn ? "  (Normal day)" : "  (Обычный день)"))
                color: cal.events[cal.selectedKey] ? cal.acc : cal.acc2
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
            }

            Rectangle {
x: 10; y: 27; width: parent.width - 20; height: 26
color: cal.bg; border.color: cal.acc; border.width: 1
Text {
anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
text: cal.isEn ? "Type holiday name or note..." : "Впиши название праздника или заметку..."
color: cal.sub; font { family: "JetBrainsMono Nerd Font"; pixelSize: 9 }
visible: noteInp.text === ""
}
TextInput {
id: noteInp
anchors { fill: parent; leftMargin: 8; rightMargin: 8; topMargin: 5; bottomMargin: 5 }
color: cal.txt; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
Keys.onReturnPressed: cal.setHoliday(noteInp.text)
Keys.onEscapePressed: Qt.quit()
}
}
Row {
x: 10; y: 59; spacing: 8
Rectangle {
width: 156; height: 24; color: cal.acc; border.color: "#ffffff"; border.width: 1
Text { anchors.centerIn: parent; text: cal.isEn ? "♥ Mark Pink" : "♥ Пометить розовым"; color: "#140824"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: cal.setHoliday(noteInp.text === "" ? "Праздник ♡" : noteInp.text) }
}
Rectangle {
width: 136; height: 24; color: cal.bg; border.color: "#ff5c8a"; border.width: 1
Text { anchors.centerIn: parent; text: cal.isEn ? "Clear Mark" : "Убрать метку"; color: "#ff5c8a"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { noteInp.text = ""; cal.setHoliday("") } }
}
}
}
}
}
