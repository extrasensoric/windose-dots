import Quickshell
import Quickshell.Wayland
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
    readonly property string crackSfx: home + "/.local/share/ocr-overlay/crack.wav"
    readonly property string voiceSfx: home + "/.local/share/ocr-overlay/voice.wav"
    property string replyMsg: "мне нравится твой выбор~"
    property string replySprite: "tsun.png"

    property int pickedIdx: -1
    property string stage: "PICK"
    property bool showCracks: false
    property var pendingCmd: []
    property int typedCount: 0

    readonly property var actions: [
        { k: "1", t: "LOCK",   s: "Super+L",  spr: "calm.png",  msg: "никуда не уходи, я присмотрю~",       cmd: [win.home + "/.local/bin/windose-lock"] },
        { k: "2", t: "SLEEP",  s: "suspend",  spr: "night.png", msg: "баиньки? ладно, я тоже подремлю~",   cmd: ["systemctl", "suspend"] },
        { k: "3", t: "REBOOT", s: "restart",  spr: "tsun.png",  msg: "сейчас всё перетряхнём и вернёмся!", cmd: ["systemctl", "reboot"] },
        { k: "4", t: "OFF",    s: "poweroff", spr: "tsun.png",  msg: "бросаешь меня?.. ну и ладно, пока~",  cmd: ["systemctl", "poweroff"] }
    ]

    function choose(idx) {
        if (stage !== "PICK") return
        pickedIdx = idx
        pendingCmd = actions[idx].cmd
        replyMsg = actions[idx].msg
        replySprite = actions[idx].spr
        showCracks = false
        stage = "CRACK"
        preCrackTimer.restart()
    }

    Timer {
        id: preCrackTimer
        interval: 500
        onTriggered: {
            win.showCracks = true
            Quickshell.execDetached(["pw-play", win.crackSfx])
            crackTimer.restart()
        }
    }

    Timer {
        id: crackTimer
        interval: 420
        onTriggered: {
            win.stage = "SAY"
            win.typedCount = 0
            typeTimer.interval = 28
            typeTimer.restart()
        }
    }

    Timer {
        id: typeTimer
        interval: 28
        repeat: true
        onTriggered: {
            const len = win.replyMsg.length
            if (win.typedCount >= len) {
                stop()
                execTimer.restart()
                return
            }
            const ch = win.replyMsg[win.typedCount]
            win.typedCount += 1
            if (ch !== " " && win.typedCount % 2 === 1) Quickshell.execDetached(["pw-play", win.voiceSfx])
            const progress = len > 0 ? (win.typedCount / len) : 0
            interval = Math.round(28 + Math.pow(progress, 1.7) * 90)
        }
    }

    Timer {
        id: execTimer
        interval: 550
        onTriggered: {
            Quickshell.execDetached(win.pendingCmd)
            Qt.quit()
        }
    }

    Rectangle { anchors.fill: parent; color: "#1f1235"; opacity: 0.62 }
    MouseArea {
        anchors.fill: parent
        onClicked: { if (win.stage === "PICK") Qt.quit() }
    }

    Item {
        width: 356; height: 184
        anchors.centerIn: parent

        Rectangle { x: 5; y: 5; width: 356; height: 184; color: "#0c0417"; opacity: 0.88 }
        Rectangle {
            anchors.fill: parent
            color: "#24163b"
            border.color: win.stage === "SAY" ? "#4d2f7a" : "#5d3b91"
            border.width: 3

            Rectangle {
                x: 3; y: 3; width: parent.width - 6; height: 22
                color: win.stage === "SAY" ? "#7a2c6b" : "#4d2f7a"
                Text {
                    x: 8; y: 4
                    text: win.stage === "SAY" ? "JINE.EXE  //  KANGEL" : "EXIT.EXE"
                    color: "#f5ecff"
                    font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 11 }
                }
                Text {
                    visible: win.stage === "PICK"
                    anchors { right: parent.right; rightMargin: 8; top: parent.top; topMargin: 4 }
                    text: "[ESC]"
                    color: "#72ecff"
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                }
            }

            Grid {
                visible: win.stage !== "SAY"
                x: 14; y: 36; columns: 2; spacing: 12

                Repeater {
                    model: win.actions
                    delegate: Item {
                        readonly property bool hov: (win.stage === "PICK") && ma.containsMouse
                        readonly property bool chosen: (win.stage === "CRACK") && (win.pickedIdx === index)
                        readonly property bool broken: (win.stage === "CRACK") && win.showCracks && (win.pickedIdx !== index)
                        width: 158; height: 62

                        Rectangle {
                            x: 3; y: 3; width: 158; height: 62
                            color: "#110620"
                            opacity: broken ? 0.35 : 0.85
                        }

                        Rectangle {
                            x: broken ? (index % 2 === 0 ? -2 : 2) : 0
                            y: hov ? -2 : (broken ? 3 : 0)
                            width: 158; height: 62
                            color: chosen ? "#572a82" : (hov ? "#432573" : (broken ? "#140924" : "#180e29"))
                            border.color: chosen ? "#72ecff" : (hov ? "#4d2f7a" : (broken ? "#4b3173" : "#72ecff"))
                            border.width: (hov || chosen) ? 3 : 2
                            opacity: broken ? 0.62 : 1.0

                            Rectangle {
                                visible: hov || chosen
                                x: 3; y: 3; width: parent.width - 6; height: 2
                                color: chosen ? "#72ecff" : "#ff99d6"
                            }

                            Text {
                                x: 10; y: 11
                                text: "[" + modelData.k + "] " + modelData.t
                                color: hov || chosen ? "#f5ecff" : "#f5ecff"
                                font { family: "JetBrainsMono Nerd Font"; bold: true; pixelSize: 12 }
                            }
                            Text {
                                x: 10; y: 34
                                text: modelData.s
                                color: hov || chosen ? "#ff99d6" : "#72ecff"
                                font { family: "JetBrainsMono Nerd Font"; pixelSize: 10 }
                            }

                            Canvas {
                                visible: broken
                                anchors.fill: parent
                                onVisibleChanged: if (visible) requestPaint()
                                onPaint: {
                                    const c = getContext("2d")
                                    c.clearRect(0, 0, width, height)
                                    const segs = [
                                        [14,0],[18,6],[22,12],[18,20],[26,28],[22,38],[30,48],[26,58],
                                        [92,0],[86,8],[94,16],[84,26],[90,36],[80,46],[86,58],
                                        [46,18],[54,22],[62,20],[70,26]
                                    ]
                                    for (let i = 0; i < segs.length; i++) {
                                        c.fillStyle = "#0c0417"; c.fillRect(segs[i][0], segs[i][1], 4, 4)
                                        c.fillStyle = "#4d2f7a"; c.fillRect(segs[i][0] + 2, segs[i][1] + 2, 2, 2)
                                    }
                                }
                            }

                            MouseArea {
                                id: ma
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: win.stage === "PICK"
                                cursorShape: Qt.PointingHandCursor
                                onEntered: Quickshell.execDetached(["pw-play", win.hoverSfx])
                                onClicked: win.choose(index)
                            }
                        }
                    }
                }
            }

            Item {
                visible: win.stage === "SAY"
                x: 14; y: 36
                width: 328; height: 134

                Rectangle {
                    x: 0; y: 6; width: 108; height: 108
                    color: "#180e29"
                    border.color: "#4d2f7a"; border.width: 2
                    clip: true

                    Image {
                        x: 2
                        y: 2 + ((typeTimer.running && win.typedCount % 2 === 1) ? -2 : 0)
                        width: 104; height: 104
                        cache: false
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        source: "file://" + win.home + "/.local/share/windose-jine/" + win.replySprite
                    }
                }

                Rectangle {
                    x: 118; y: 14; width: 210; height: 92
                    color: "#180e29"
                    border.color: "#72ecff"; border.width: 2

                    Text {
                        x: 12; y: 14
                        width: 186
                        wrapMode: Text.WordWrap
                        lineHeight: 1.25
                        text: win.replyMsg.slice(0, win.typedCount)
                        color: "#f5ecff"
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 }
                    }
                }
            }
        }
    }

    Shortcut { sequence: "1"; onActivated: win.choose(0) }
    Shortcut { sequence: "2"; onActivated: win.choose(1) }
    Shortcut { sequence: "3"; onActivated: win.choose(2) }
    Shortcut { sequence: "4"; onActivated: win.choose(3) }
    Shortcut { sequence: "Escape"; onActivated: { if (win.stage === "PICK") Qt.quit() } }
}
