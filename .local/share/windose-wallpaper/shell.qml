import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "windose-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    color: "#180b2b"

    readonly property string home: Quickshell.env("HOME")
    property int rev: 1
    property string theme: "dark"

    Process {
        id: watchProc
        command: ["sh", "-c", "[ -f ~/.config/windose-current-wall ] && stat -c %Y ~/.config/windose-current-wall || echo 0"]
        property string lastMtime: ""
        stdout: SplitParser {
            onRead: (d) => {
                let m = d.trim()
                if (m !== watchProc.lastMtime) {
                    watchProc.lastMtime = m
                    root.rev += 1
                }
            }
        }
    }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: watchProc.running = true }
    Component.onCompleted: {
        if (!Quickshell.env("SKIP_INIT")) watchProc.running = true
    }

    Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        smooth: false
        source: "file://" + root.home + "/.local/share/windose-wallpaper/current.png?r=" + root.rev
    }
}
