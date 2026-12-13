import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: pet
    visible: true
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "windose-pet"
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region { item: card }

    readonly property string home: Quickshell.env("HOME") || ""
    property string lang: "ru"
    readonly property bool isEn: lang === "en"
    property int love: 80
    property int stress: 20
    property int sugar: 65
    property string mood: "CALM"

    Process {
        id: statProc
        command: ["sh", "-c", "printf '%s\n' \"$($HOME/.local/bin/windose-lang get)\"; cat \"$HOME/.config/overdose-pet.state\" 2>/dev/null || printf '80|20|65\n'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = text.trim().split("\n")
                if (lines.length > 0) pet.lang = lines[0].trim() || "ru"
                if (lines.length > 1) {
                    let p = lines[1].split("|")
                    if (p.length >= 3) {
                        pet.love = parseInt(p[0])
                        pet.stress = parseInt(p[1])
                        pet.sugar = parseInt(p[2])
                    }
                }
                if (isNaN(pet.love)) pet.love = 80
                if (isNaN(pet.stress)) pet.stress = 20
                if (isNaN(pet.sugar)) pet.sugar = 65
                pet.mood = (pet.stress >= 75 || pet.sugar <= 15) ? "TSUN" : "CALM"
            }
        }
    }

    function act(dl, ds, dsu, m, ruMsg, enMsg) {
        love = Math.max(0, Math.min(100, love + dl))
        stress = Math.max(0, Math.min(100, stress + ds))
        sugar = Math.max(0, Math.min(100, sugar + dsu))
        mood = (stress >= 75 || sugar <= 15) ? "TSUN" : m
        let payload = love + "|" + stress + "|" + sugar + "\n"
        Quickshell.execDetached(["sh", "-c", "printf '%b' \"$1\" > ~/.config/overdose-pet.state", "sh", payload])
        Quickshell.execDetached([home + "/.local/bin/windose-say", mood, isEn ? enMsg : ruMsg])
    }

    Process {
        id: langPoll
        command: ["sh", "-c", "cat ~/.config/windose-lang 2>/dev/null || echo ru"]
        stdout: StdioCollector { onStreamFinished: { let l = text.trim(); if (l) pet.lang = l } }
    }
    Timer { interval: 800; running: true; repeat: true; triggeredOnStart: true; onTriggered: { if (!langPoll.running) langPoll.running = true } }

    Component.onCompleted: statProc.running = true

    Rectangle {
        id: card
        x: Math.max(20, pet.width - width - 38)
        y: Math.max(40, pet.height - height - 165)
        width: 310; height: 236
        color: "#1a0c30"; border.color: "#ff74c6"; border.width: 2

        Rectangle {
            id: hdr; x: 2; y: 2; width: parent.width - 4; height: 24; color: "#4d2f7a"
            Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: pet.isEn ? "🎀 KANGEL // TAMAGOTCHI" : "🎀 KANGEL // ТАМАГОЧИ"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
            Rectangle {
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                width: 16; height: 16; color: "#ff5c8a"
                Text { anchors.centerIn: parent; text: "×"; color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
            }
            MouseArea {
                anchors { left: parent.left; right: parent.right; top: parent.top; bottom: parent.bottom; rightMargin: 24 }
                property point startPos
                onPressed: (m) => { startPos = Qt.point(m.x, m.y) }
                onPositionChanged: (m) => { if (pressed) { card.x += m.x - startPos.x; card.y += m.y - startPos.y } }
            }
        }

        Column {
            x: 12; y: 34; width: parent.width - 24; spacing: 8

            Column {
                width: parent.width; spacing: 3
                Text { text: (pet.isEn ? "♡ Love: " : "♡ Любовь: ") + pet.love + "%"; color: "#ff74c6"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Rectangle { width: parent.width; height: 10; color: "#120722"; border.color: "#ff74c6"; border.width: 1; Rectangle { width: (parent.width - 2) * (pet.love / 100); height: 8; x: 1; y: 1; color: "#ff74c6" } }
            }

            Column {
                width: parent.width; spacing: 3
                Text { text: (pet.isEn ? "⚡ Stress: " : "⚡ Стресс: ") + pet.stress + "%"; color: "#72ecff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Rectangle { width: parent.width; height: 10; color: "#120722"; border.color: "#72ecff"; border.width: 1; Rectangle { width: (parent.width - 2) * (pet.stress / 100); height: 8; x: 1; y: 1; color: pet.stress >= 75 ? "#ff3e7f" : "#72ecff" } }
            }

            Column {
                width: parent.width; spacing: 3
                Text { text: (pet.isEn ? "🍰 Sugar: " : "🍰 Сахар: ") + pet.sugar + "%"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Rectangle { width: parent.width; height: 10; color: "#120722"; border.color: "#ffb84d"; border.width: 1; Rectangle { width: (parent.width - 2) * (pet.sugar / 100); height: 8; x: 1; y: 1; color: "#ffb84d" } }
            }

            Grid {
                columns: 2; spacing: 6; width: parent.width
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#ff74c6"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "💕 Headpat" : "💕 Погладить"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(10, -12, -3, "CALM", "мур-мур~ спасибо за ласку! ♡", "purr~ thank you for the headpats! ♡") } }
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#ffb84d"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "🍰 Give Sweet" : "🍰 Вкусняшка"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(8, -8, 22, "CALM", "ням-ням! тортик просто супер~ ✨", "nom-nom! that cake was delicious~ ✨") } }
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#72ecff"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "📡 Start Stream" : "📡 Запустить стрим"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(14, 18, -12, "CALM", "выходим в прямой эфир! держись рядом~", "going live now! stay right beside me~") } }
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#a8ffcf"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "💤 Rest / Sleep" : "💤 Отдохнуть"; color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(4, -22, -6, "CALM", "фух... немного отдохну и снова в бой~", "phew... taking a quick nap before the next stream~") } }
            }
        }
    }
}
