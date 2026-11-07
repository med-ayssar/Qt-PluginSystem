import QtQuick
import QtQuick.Controls
import QtQuick.Effects

Page {
    id: root

    property string operatorName: ""
    property string operatorLetter: ""
    property real progress: 0
    property bool handingOff: false

    readonly property color yellow: "#D6FF3F"
    readonly property color ink: "#FFFFFF"
    readonly property color muted: "#A1A1A1"

    background: Rectangle {
        color: "#000000"
    }

    signal finished(string name, string letter, real gridPhase)

    GroundGrid {
        id: terrain
        anchors.fill: parent
        z: 0
        moving: root.progress < 100
        pitch: 0
    }

    SequentialAnimation {
        running: true
        NumberAnimation {
            target: root
            property: "progress"
            from: 0
            to: 100
            duration: 3600
            easing.type: Easing.InOutCubic
        }
        ScriptAction {
            script: {
                if (root.handingOff)
                    return
                root.handingOff = true
                terrain.moving = false
                settle.start()
            }
        }
    }

    SequentialAnimation {
        id: settle
        ParallelAnimation {
            NumberAnimation {
                target: terrain
                property: "pitch"
                to: 1
                duration: 700
                easing.type: Easing.InOutCubic
            }
            NumberAnimation {
                target: widgetTurn
                property: "angle"
                to: 90
                duration: 420
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                target: widget
                property: "opacity"
                to: 0
                duration: 420
            }
        }
        NumberAnimation {
            target: terrain
            property: "dots"
            to: 1
            duration: 560
            easing.type: Easing.InOutQuad
        }
        ScriptAction {
            script: Qt.callLater(function() {
                root.finished(root.operatorName, root.operatorLetter, terrain.flightPhase)
            })
        }
    }

    Item {
        id: widget
        width: 280
        height: 308
        anchors.centerIn: parent
        z: 2
        clip: true

        transform: Rotation {
            id: widgetTurn
            origin.x: widget.width / 2
            origin.y: widget.height / 2
            axis { x: 0; y: 1; z: 0 }
            angle: 0
        }

        ShaderEffectSource {
            id: frostSource
            anchors.fill: parent
            sourceItem: terrain
            live: true
            smooth: true
            sourceRect: {
                const origin = widget.mapToItem(terrain, 0, 0)
                return Qt.rect(origin.x, origin.y, widget.width, widget.height)
            }
            layer.enabled: true
            layer.smooth: true
            layer.effect: MultiEffect {
                blurEnabled: true
                blur: 1.0
                blurMax: 16
                autoPaddingEnabled: false
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#0C121838"
        }
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.color: "#8EA4B8"
            border.width: 1
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 2
            color: root.yellow
        }
        Rectangle { x: 8; y: 8; width: 14; height: 1; color: root.yellow }
        Rectangle { x: 8; y: 8; width: 1; height: 14; color: root.yellow }
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: 8
            anchors.topMargin: 8
            width: 14
            height: 1
            color: root.yellow
        }
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: 8
            anchors.topMargin: 8
            width: 1
            height: 14
            color: root.yellow
        }
        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 8
            anchors.bottomMargin: 8
            width: 14
            height: 1
            color: root.yellow
        }
        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 8
            anchors.bottomMargin: 8
            width: 1
            height: 14
            color: root.yellow
        }
        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 8
            anchors.bottomMargin: 8
            width: 14
            height: 1
            color: root.yellow
        }
        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 8
            anchors.bottomMargin: 8
            width: 1
            height: 14
            color: root.yellow
        }

        Item {
            id: dial
            width: 156
            height: 156
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 36

            Canvas {
                id: ring
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    const c = width * 0.5
                    const radius = c - 8
                    ctx.lineWidth = 7
                    ctx.lineCap = "round"
                    ctx.strokeStyle = "#24303A"
                    ctx.beginPath()
                    ctx.arc(c, c, radius, 0, Math.PI * 2)
                    ctx.stroke()
                    if (root.progress > 0.4) {
                        ctx.strokeStyle = root.yellow
                        ctx.beginPath()
                        ctx.arc(c, c, radius, -Math.PI / 2, -Math.PI / 2 + (root.progress / 100) * Math.PI * 2)
                        ctx.stroke()
                    }
                }
            }

            Label {
                anchors.centerIn: parent
                text: Math.round(root.progress) + "%"
                color: root.ink
                font.pixelSize: 28
                font.weight: Font.Medium
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: dial.bottom
            anchors.topMargin: 22
            text: "Loading modules"
            color: root.muted
            font.pixelSize: 14
            font.letterSpacing: 1.2
        }
    }

    onProgressChanged: ring.requestPaint()
}
