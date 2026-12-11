import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    Component.onCompleted: Quickshell.execDetached(["rm", "-f", "/tmp/windose-shot-hesitated"])
    Timer {
        id: hesitateTimer
        interval: 2000
        running: true
        repeat: false
        onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/windose-say", "shot_wait"])
    }

    id: r
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property string shot: Quickshell.env("OCR_SHOT") || ""
    property string sfx: Quickshell.env("OCR_SFX") || ""
    property string hoverSfx: Quickshell.env("OCR_HOVER_SFX") || ((Quickshell.env("HOME") || "") + "/.local/share/ocr-overlay/hover.wav")
    property bool drag: false; property bool pick: false; property bool burst: false
    property string act: "OCR"
    property real x0: 0; property real y0: 0; property real x1: 0; property real y1: 0
    readonly property int p: 4
    readonly property real rx: Math.round(Math.min(x0, x1) / p) * p
    readonly property real ry: Math.round(Math.min(y0, y1) / p) * p
    readonly property real rw: Math.round(Math.abs(x1 - x0) / p) * p
    readonly property real rh: Math.round(Math.abs(y1 - y0) / p) * p
    readonly property var pal: ["#ff79c6", "#ffc7ea", "#8cf4ff", "#fff8fc", "#8b68ff"]
    readonly property var hmap: [".1.1.", "11111", "11111", ".111.", "..1.."]
    property var g: []

    function go(a) {
        if (!pick || burst) return
        act = a; burst = true
        if (sfx) Quickshell.execDetached(["pw-play", sfx])
        spawn(105, true); done.start()
    }

    function heart(c, ox, oy, u, col) {
        c.fillStyle = "#4b2369"
        for (let y = 0; y < 5; y++) for (let x = 0; x < 5; x++)
            if (hmap[y][x] === "1") c.fillRect(ox + x * u - 1, oy + y * u - 1, u + 2, u + 2)
        c.fillStyle = col
        for (let y = 0; y < 5; y++) for (let x = 0; x < 5; x++)
            if (hmap[y][x] === "1") c.fillRect(ox + x * u, oy + y * u, u, u)
    }

    function spawn(n, b) {
        if (rw < 8 || rh < 8) return
        for (let i = 0; i < n; i++) {
            const s = Math.floor(Math.random() * 4)
            let px = rx, py = ry, nx = 0, ny = 0
            if (s === 0) { px += Math.random() * rw; ny = -1 }
            else if (s === 1) { px += Math.random() * rw; py += rh; ny = 1 }
            else if (s === 2) { py += Math.random() * rh; nx = -1 }
            else { px += rw; py += Math.random() * rh; nx = 1 }
            const f = (Math.random() - 0.5) * 1.6, sp = b ? 2 + Math.random() * 3.2 : 0.6 + Math.random() * 1.3
            g.push({ x: px, y: py, vx: (nx - ny * f) * sp, vy: (ny + nx * f) * sp - (b ? 0.5 : 0.2),
                kind: Math.random(), col: pal[Math.floor(Math.random() * pal.length)], life: 1 })
        }
        if (g.length > 360) g.splice(0, g.length - 360)
    }

    Image { anchors.fill: parent; source: r.shot ? "file://" + r.shot : ""; cache: false }

    Canvas {
        id: fx; anchors.fill: parent
        onPaint: {
            const c = getContext("2d"), p = r.p
            c.imageSmoothingEnabled = false; c.clearRect(0, 0, width, height)
            c.fillStyle = "rgba(42,24,68,0.44)"; c.fillRect(0, 0, width, height)
            c.fillStyle = "rgba(255,210,242,0.09)"
            for (let y = 0; y < height; y += p * 2)
                for (let x = ((y / (p * 2)) % 2) * p; x < width; x += p * 2) c.fillRect(x, y, p, p)
            if (r.rw >= 8 && r.rh >= 8) {
                const bar = r.ry >= 30, bh = bar ? 22 : 0
                const fx0 = r.rx - p * 2, fy0 = r.ry - bh - (bar ? p : p * 2)
                const fw = r.rw + p * 4, fh = r.rh + bh + (bar ? p * 3 : p * 4)
                c.fillStyle = "rgba(46,20,70,0.72)"; c.fillRect(fx0 + p, fy0 + p, fw, fh)
                c.fillStyle = "#4b2369"; c.fillRect(fx0, fy0, fw, fh)
                c.fillStyle = "#f9eaf6"; c.fillRect(fx0 + p, fy0 + p, fw - p * 2, fh - p * 2)
                c.clearRect(r.rx, r.ry, r.rw, r.rh)
                if (bar) {
                    const bx = r.rx - p, by = r.ry - bh, bw = r.rw + p * 2
                    c.fillStyle = r.burst ? "#ff79c6" : "#b396ff"; c.fillRect(bx, by, bw, bh)
                    c.fillStyle = "#4b2369"; c.fillRect(bx, by + bh - 2, bw, 2)
                    r.heart(c, bx + 6, by + 5, 2, "#ff6ec7")
                    c.fillStyle = "#3a1954"; c.font = "bold 11px monospace"
                    if (bw > 74) c.fillText(r.burst ? r.act + "..." : "OCR.EXE", bx + 22, by + 14)
                }
            }
            for (const q of r.g) {
                const gx = Math.round(q.x / p) * p, gy = Math.round(q.y / p) * p
                c.globalAlpha = q.life > 0.5 ? 1 : 0.45
                if (q.kind > 0.9) r.heart(c, gx, gy, 2, q.col)
                else if (q.kind > 0.78) { c.fillStyle = q.col; c.fillRect(gx, gy - p, p, p * 3); c.fillRect(gx - p, gy, p * 3, p) }
                else { c.fillStyle = q.col; c.fillRect(gx, gy, p, p) }
            }
            c.globalAlpha = 1
        }
    }

    Row {
        id: dock; visible: r.pick && !r.burst; spacing: 10
        x: Math.max(8, Math.min(r.width - width - 8, r.rx + r.rw - width + r.p * 2))
        y: (r.ry + r.rh + height + 18 < r.height) ? (r.ry + r.rh + 14) : Math.max(8, r.ry - height - 34)

        Repeater {
            model: [
                { k: "IMG", bar: "SHOT.EXE [1]", title: "Скриншот", sub: "картинка в буфер" },
                { k: "OCR", bar: "TEXT.EXE [2]", title: "Распознать", sub: "текст в буфер" }
            ]
            delegate: Item {
                width: 158; height: 68
                Rectangle { x: 4; y: 4; width: 158; height: 68; color: "#140824"; opacity: 0.84 }
                Rectangle {
                    anchors.fill: parent
                    color: ma.containsMouse ? "#38215c" : "#25143f"
                    border.color: ma.containsMouse ? "#c89bff" : "#5d3b91"; border.width: 3
                    Rectangle {
                        x: 3; y: 3; width: parent.width - 6; height: 19
                        color: ma.containsMouse ? "#9d6bff" : "#5e389e"
                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 2; color: "#190b2e" }
                        Text { x: 7; y: 3; text: modelData.bar; color: "#f3e8ff"; font.family: "monospace"; font.bold: true; font.pixelSize: 10 }
                    }
                    Text { x: 10; y: 27; text: modelData.title; color: "#f7efff"; font.family: "monospace"; font.bold: true; font.pixelSize: 13 }
                    Text { x: 10; y: 46; text: modelData.sub; color: "#c4a8eb"; font.family: "monospace"; font.pixelSize: 10 }
                }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: if (r.hoverSfx) Quickshell.execDetached(["pw-play", r.hoverSfx]); onClicked: r.go(modelData.k) }
            }
        }
    }

    Timer {
        interval: 33; running: true; repeat: true
        onTriggered: {
            if (r.drag) r.spawn(8, false)
            for (let i = r.g.length - 1; i >= 0; i--) {
                const q = r.g[i]; q.x += q.vx * 2; q.y += q.vy * 2; q.vy += 0.06; q.life -= 0.06
                if (q.life <= 0) r.g.splice(i, 1)
            }
            fx.requestPaint()
        }
    }
    Timer { id: done; interval: 320; onTriggered: { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/windose-say", "shot_good"]); console.log(`REGION:${r.act}:${r.rx},${r.ry} ${r.rw}x${r.rh}`); Qt.quit() } }
    MouseArea {
        anchors.fill: parent; enabled: !r.pick && !r.burst; cursorShape: Qt.CrossCursor
        onPressed: e => { hesitateTimer.stop(); r.drag = true; r.x0 = r.x1 = e.x; r.y0 = r.y1 = e.y }
        onPositionChanged: e => { if (r.drag) { r.x1 = e.x; r.y1 = e.y } }
        onReleased: {
            if (!r.drag) return; r.drag = false
            if (r.rw < 8 || r.rh < 8) { Qt.quit(); return }
            r.pick = true
        }
    }
    Shortcut { sequence: "1"; onActivated: r.go("IMG") }
    Shortcut { sequence: "2"; onActivated: r.go("OCR") }
    Shortcut { sequence: "Return"; onActivated: r.go("OCR") }
    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }
}
