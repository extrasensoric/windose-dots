import "windose-i18n.js" as I18n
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
        command: ["sh", "-c", "printf '%s\n' "$($HOME/.local/bin/windose-lang get)"; printf "lang=%s\n" "$($HOME/.local/bin/windose-lang get)"; cat ~/.config/windose-pet.state 2>/dev/null || printf 'love=80\nstress=20\nsugar=65\nmood=CALM\n'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let lines = text.trim().split("\n")
                if (lines.length > 0) pet.lang = lines[0].trim() || "ru"
                for (let i = 1; i < lines.length; i++) {
                    let kv = lines[i].split("=")
                    if (kv[0] === "lang") pet.lang = kv[1] || "ru";
                    if (kv[0] === "love") pet.love = parseInt(kv[1]) || 80
                    if (kv[0] === "stress") pet.stress = parseInt(kv[1]) || 20
                    if (kv[0] === "sugar") pet.sugar = parseInt(kv[1]) || 65
                    if (kv[0] === "mood") pet.mood = kv[1] || "CALM"
                }
            }
        }
    }

    function act(dl, ds, dsu, m, ruMsg, enMsg) {
        love = Math.max(0, Math.min(100, love + dl))
        stress = Math.max(0, Math.min(100, stress + ds))
        sugar = Math.max(0, Math.min(100, sugar + dsu))
        mood = (stress >= 75 || sugar <= 15) ? "TSUN" : m
        let payload = `love=${love}\nstress=${stress}\nsugar=${sugar}\nmood=${mood}\n`
        Quickshell.execDetached(["sh", "-c", "printf '%b' "$1" > ~/.config/windose-pet.state", "sh", payload])
        Quickshell.execDetached([home + "/.local/bin/windose-say", mood, isEn ? enMsg : ruMsg])
    }

    Component.onCompleted: statProc.running = true

    Rectangle {
        id: card
        x: Math.max(20, pet.width - width - 38)
        y: Math.max(40, pet.height - height - 165)
        width: 310; height: 236
        color: "#1a0c30"; border.color: "#ff74c6"; border.width: 2

        Rectangle {
            id: hdr; x: 2; y: 2; width: parent.width - 4; height: 24; color: "#4d2f7a"
            Text { anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } text: pet.isEn ? "🎀 KANGEL // TAMAGOTCHI" : I18n.t(pet.lang, "pet_title", "🎀 KANGEL // ТАМАГОЧИ"); color: "#ffffff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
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
                Text { text: (pet.isEn ? "♡ Love: " : I18n.t(pet.lang, "pet_love", "♡ Любовь: ")) + pet.love + "%"; color: "#ff74c6"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Rectangle { width: parent.width; height: 10; color: "#120722"; border.color: "#ff74c6"; border.width: 1; Rectangle { width: (parent.width - 2) * (pet.love / 100); height: 8; x: 1; y: 1; color: "#ff74c6" } }
            }

            Column {
                width: parent.width; spacing: 3
                Text { text: (pet.isEn ? "⚡ Stress: " : I18n.t(pet.lang, "pet_stress", "⚡ Стресс: ")) + pet.stress + "%"; color: "#72ecff"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Rectangle { width: parent.width; height: 10; color: "#120722"; border.color: "#72ecff"; border.width: 1; Rectangle { width: (parent.width - 2) * (pet.stress / 100); height: 8; x: 1; y: 1; color: pet.stress >= 75 ? "#ff3e7f" : "#72ecff" } }
            }

            Column {
                width: parent.width; spacing: 3
                Text { text: (pet.isEn ? "🍰 Sugar: " : I18n.t(pet.lang, "pet_sugar", "🍰 Сахар: ")) + pet.sugar + "%"; color: "#ffb84d"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } }
                Rectangle { width: parent.width; height: 10; color: "#120722"; border.color: "#ffb84d"; border.width: 1; Rectangle { width: (parent.width - 2) * (pet.sugar / 100); height: 8; x: 1; y: 1; color: "#ffb84d" } }
            }

            Grid {
                columns: 2; spacing: 6; width: parent.width
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#ff74c6"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "💕 Headpat" : I18n.t(pet.lang, "pet_pat", "💕 Погладить"); color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(10, -12, -3, "CALM", "мур-мур~ спасибо за ласку! ♡", "purr~ thank you for the headpats! ♡") } }
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#ffb84d"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "🍰 Give Sweet" : I18n.t(pet.lang, "pet_sweet", "🍰 Вкусняшка"); color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(8, -8, 22, "CALM", "ням-ням! тортик просто супер~ ✨", "nom-nom! that cake was delicious~ ✨") } }
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#72ecff"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "📡 Start Stream" : I18n.t(pet.lang, "pet_stream", "📡 Запустить стрим"); color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(14, 18, -12, "CALM", "выходим в прямой эфир! держись рядом~", "going live now! stay right beside me~") } }
                Rectangle { width: 140; height: 28; color: "#2d164d"; border.color: "#a8ffcf"; border.width: 1; Text { anchors.centerIn: parent; text: pet.isEn ? "💤 Rest / Sleep" : I18n.t(pet.lang, "pet_rest", "💤 Отдохнуть"); color: "#fff0f8"; font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 } } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pet.act(4, -22, -6, "CALM", "фух... немного отдохну и снова в бой~", "phew... taking a quick nap before the next stream~") } }
            }
        }
    }
}
