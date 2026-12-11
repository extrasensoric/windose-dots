import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

PanelWindow {
    id: win
    anchors { bottom: true; right: true }
    margins { bottom: 36; right: 160 }
    implicitWidth: 324
    implicitHeight: 462
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string hoverSfx: home + "/.local/share/ocr-overlay/hover.wav"
    readonly property string openSfx: home + "/.local/share/ocr-overlay/clip-open.wav"
    readonly property string crackSfx: home + "/.local/share/ocr-overlay/crack.wav"

    property string title: "NO TRACK"
    property string artist: "—"
    property string artUrl: ""
    property bool playing: false
    property bool shuffle: false
    property string loop: "None"
    property real posSec: 0
    property real lenSec: 0

    property bool closing: false
    property real fadeAlpha: 1.0
    property real shatterShift: 0.0

    function fmtTime(sec) {
        if (!sec || sec < 0 || isNaN(sec)) return "0:00"
        const s = Math.floor(sec)
        const m = Math.floor(s / 60)
        const r = s % 60
        return m + ":" + (r < 10 ? "0" : "") + r
    }

    function runCmd(args) {
        if (closing) return
        Quickshell.execDetached([home + "/.local/bin/windose-sfx", "hover"])
        Quickshell.execDetached(args)
        pollTimer.restart()
    }

    function triggerClose() {
        if (closing) return
        closing = true
        Quickshell.execDetached(["pw-play", crackSfx])
        crackOverlay.requestPaint()
        dissolveTimer.restart()
    }

    Component.onCompleted: Quickshell.execDetached([home + "/.local/bin/windose-sfx", "open"])

    Process {
        id: closePoll
        command: ["sh", "-c", "[ -f /tmp/windose-player-close ] && rm -f /tmp/windose-player-close && echo 1"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() === "1") win.triggerClose()
            }
        }
    }

    Timer {
        interval: 60; running: !win.closing; repeat: true
        onTriggered: { if (!closePoll.running) closePoll.running = true }
    }

    Timer {
        id: dissolveTimer
        interval: 24; repeat: true
        onTriggered: {
            win.shatterShift += 1.4
            win.fadeAlpha = Math.max(0.0, win.fadeAlpha - 0.065)
            if (win.fadeAlpha <= 0.0) {
                stop()
                Qt.quit()
            }
        }
    }

    Process {
        id: metaProc
        command: ["sh", "-c", "playerctl metadata --format '{{status}}|||{{title}}|||{{artist}}|||{{mpris:artUrl}}|||{{position}}|||{{mpris:length}}|||{{shuffle}}|||{{loop}}' 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = text.trim()
                if (!s) {
                    win.title = "STOPPED"
                    win.artist = "—"
                    win.playing = false
                    return
                }
                const p = s.split("|||")
                win.playing = (p.length > 0 && p[0] === "Playing")
                win.title = (p.length > 1 && p[1]) ? p[1].trim() : "UNKNOWN"
                win.artist = (p.length > 2 && p[2]) ? p[2].trim() : "—"
                win.artUrl = (p.length > 3 && p[3]) ? p[3].trim() : ""
                win.posSec = (p.length > 4 ? (parseFloat(p[4]) || 0) : 0) / 1000000.0
                win.lenSec = (p.length > 5 ? (parseFloat(p[5]) || 0) : 0) / 1000000.0
                win.shuffle = (p.length > 6 && p[6].toLowerCase() === "true")
                win.loop = (p.length > 7 && p[7]) ? p[7].trim() : "None"
            }
        }
    }

    Timer {
        id: pollTimer
        interval: 400; running: !win.closing; repeat: true; triggeredOnStart: true
        onTriggered: { if (!metaProc.running) metaProc.running = true }
    }

    Shortcut { sequence: "Escape"; onActivated: win.triggerClose() }
    Shortcut { sequence: "Space"; onActivated: win.runCmd(["playerctl", "play-pause"]) }

    Item {
        width: 316; height: 454
        opacity: win.fadeAlpha
        y: -win.shatterShift * 0.45

        Rectangle { x: 5; y: 5; width: 312; height: 450; color: "#0c0417"; opacity: 0.88 }
        Rectangle {
            width: 312; height: 450
            color: "#24163b"
            border.color: win.closing ? "#4d2f7a" : "#5d3b91"
            border.width: 3

            Rectangle {
                x: 3; y: 3; width: parent.width - 6; height: 22
                color: win.closing ? "#7a2c6b" : "#4d2f7a"
                Text {
                    x: 8; y: 4
                    text: "PLAYER.EXE  //  WINDOSE"
                    color: "#f5ecff"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                }
                Text {
                    anchors { right: parent.right; rightMargin: 8; top: parent.top; topMargin: 4 }
                    text: "[×]"
                    color: "#72ecff"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 10 }
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor
                        onClicked: win.triggerClose()
                    }
                }
            }

            Rectangle {
                x: 16 - win.shatterShift * 0.3; y: 34; width: 280; height: 248
                color: "#180e29"
                border.color: win.playing ? "#4d2f7a" : "#5d3b91"
                border.width: 2
                clip: true

                Image {
                    id: coverImg
                    anchors.fill: parent
                    anchors.margins: 2
                    fillMode: Image.PreserveAspectCrop
                    cache: false
                    source: win.artUrl
                }

                Text {
                    visible: coverImg.status !== Image.Ready
                    anchors.centerIn: parent
                    text: "♪ NO COVER ♪"
                    color: "#9c82c4"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 14 }
                }
            }

            Text {
                x: 16 + win.shatterShift * 0.4; y: 292; width: 280
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: win.title
                color: "#f5ecff"
                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
            }

            Text {
                x: 16 - win.shatterShift * 0.25; y: 313; width: 280
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: win.artist
                color: "#72ecff"
                font { family: "JetBrainsMono Nerd Font"; pixelSize: 11 }
            }

            Item {
                x: 16; y: 338; width: 280; height: 14

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width; height: 6
                    color: "#1f1235"
                    border.color: "#5d3b91"; border.width: 1

                    Rectangle {
                        height: parent.height
                        width: win.lenSec > 0 ? Math.min(parent.width, parent.width * (win.posSec / win.lenSec)) : 0
                        color: "#5d3b91"
                    }
                }

                Rectangle {
                    y: 2; width: 6; height: 10
                    x: win.lenSec > 0 ? Math.max(0, Math.min(parent.width - 6, parent.width * (win.posSec / win.lenSec) - 3)) : 0
                    color: "#72ecff"
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (win.lenSec <= 0) return
                        const target = Math.floor((mouse.x / width) * win.lenSec)
                        win.runCmd(["playerctl", "position", String(target)])
                    }
                }
            }

            Text {
                x: 16; y: 356; width: 280
                horizontalAlignment: Text.AlignHCenter
                text: win.fmtTime(win.posSec) + "  /  " + win.fmtTime(win.lenSec)
                color: "#9c82c4"
                font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
            }

            Row {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 18 + win.shatterShift * 0.3 }
                spacing: 12

                Rectangle {
                    width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter
                    color: shufMa.containsMouse ? "#362059" : "#180e29"
                    border.color: win.shuffle ? "#4d2f7a" : "#5d3b91"
                    border.width: 2
                    Text {
                        anchors.centerIn: parent; text: "⇄"
                        color: win.shuffle ? "#4d2f7a" : "#9c82c4"
                        font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 13 }
                    }
                    MouseArea {
                        id: shufMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: win.runCmd(["playerctl", "shuffle", "Toggle"])
                    }
                }

                Rectangle {
                    width: 38; height: 38; anchors.verticalCenter: parent.verticalCenter
                    color: prevMa.containsMouse ? "#362059" : "#180e29"
                    border.color: prevMa.containsMouse ? "#72ecff" : "#5d3b91"
border.width: 2
Text {
anchors.centerIn: parent; text: "⏮"
color: "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
}
MouseArea {
id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: win.runCmd(["playerctl", "previous"])
}
}
Rectangle {
width: 48; height: 48; anchors.verticalCenter: parent.verticalCenter
color: playMa.containsMouse ? "#4d2f7a" : "#5d3b91"
border.color: "#1f1235"
border.width: 2
Text {
anchors.centerIn: parent
text: win.playing ? "⏸" : "▶"
color: "#1f1235"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 18 }
}
MouseArea {
id: playMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: win.runCmd(["playerctl", "play-pause"])
}
}
Rectangle {
width: 38; height: 38; anchors.verticalCenter: parent.verticalCenter
color: nextMa.containsMouse ? "#362059" : "#180e29"
border.color: nextMa.containsMouse ? "#72ecff" : "#5d3b91"
border.width: 2
Text {
anchors.centerIn: parent; text: "⏭"
color: "#f5ecff"
font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
}
MouseArea {
id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: win.runCmd(["playerctl", "next"])
}
}
Rectangle {
width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter
color: loopMa.containsMouse ? "#362059" : "#180e29"
border.color: win.loop !== "None" ? "#72ecff" : "#5d3b91"
border.width: 2
Text {
anchors.centerIn: parent
text: win.loop === "Track" ? "↻1" : "↻"
color: win.loop !== "None" ? "#72ecff" : "#9c82c4"
font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
}
MouseArea {
id: loopMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
onClicked: {
const nxt = win.loop === "None" ? "Playlist" : (win.loop === "Playlist" ? "Track" : "None")
win.runCmd(["playerctl", "loop", nxt])
}
}
}
}
Canvas {
id: crackOverlay
visible: win.closing
anchors.fill: parent
onPaint: {
const c = getContext("2d")
c.clearRect(0, 0, width, height)
const raw = "24,0,46,64,30,132,68,210,44,296,86,388,62,450;276,0,248,72,268,150,224,234,254,320,210,404,232,450;0,180,68,210,148,196,224,234,312,216;68,210,120,256,164,284;224,234,176,272,140,312"
const branches = raw.split(";")
for (let i = 0; i < branches.length; i++) {
const nums = branches[i].split(",")
for (let j = 0; j < nums.length - 3; j += 2) {
const x0 = parseInt(nums[j], 10)
const y0 = parseInt(nums[j + 1], 10)
const x1 = parseInt(nums[j + 2], 10)
const y1 = parseInt(nums[j + 3], 10)
const steps = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)) / 4
for (let s = 0; s <= steps; s++) {
const px = Math.round((x0 + (x1 - x0) * (s / steps)) / 4) * 4
const py = Math.round((y0 + (y1 - y0) * (s / steps)) / 4) * 4
c.fillStyle = "#0c0417"; c.fillRect(px, py, 6, 6)
c.fillStyle = "#4d2f7a"; c.fillRect(px + 2, py + 2, 4, 4)
c.fillStyle = "#72ecff"; c.fillRect(px + 4, py, 2, 2)
}
}
}
}
}
}
}
}
