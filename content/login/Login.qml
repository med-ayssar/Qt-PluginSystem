import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Page {
    id: page
    property var authIsReady

    readonly property color ink: "#FFFFFF"
    readonly property color muted: "#A1A1A1"
    readonly property color faint: "#6B6B6B"
    readonly property color line: "#242424"
    readonly property color field: "#0A0A0A"
    readonly property color yellow: "#D6FF3F"
    readonly property color friendly: "#9BB6FF"

    function authenticate() {
        if (emailInput.text.length === 0 || passwordInput.text.length === 0)
            return
        loginState.clear()
        loginState.wait()
        loginManager.verify(emailInput.text, passwordInput.text)
    }

    background: Rectangle {
        color: "#000000"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            id: stage
            Layout.fillWidth: true
            Layout.fillHeight: true

            Item {
                id: backdrop
                anchors.fill: parent

                Canvas {
                    id: terrain
                    anchors.fill: parent
                    property real flightPhase: 0

                    NumberAnimation on flightPhase {
                        from: 0
                        to: 1
                        duration: 14000
                        loops: Animation.Infinite
                        running: true
                    }
                    onFlightPhaseChanged: requestPaint()

                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.reset()
                        ctx.lineWidth = 1
                        ctx.lineJoin = "round"

                        const zoom = 5
                        const cols = 34
                        const rows = 32
                        const zNear = 28
                        const zStep = 14
                        const period = rows * zStep
                        const scroll = terrain.flightPhase * period
                        const halfW = 240 * zoom
                        const horizon = height * 0.2
                        const focal = Math.min(width, height) * 0.92 / zoom
                        const camH = 34 * zoom * zoom

                        function viewZ(i) {
                            let z = zNear + i * zStep - scroll
                            if (z < zNear)
                                z += period
                            return z
                        }

                        const waterY = 5

                        function wrapDist(a, b, span) {
                            let d = (a - b) % span
                            if (d > span * 0.5)
                                d -= span
                            if (d < -span * 0.5)
                                d += span
                            return d
                        }

                        function sample(x, z) {
                            // Peaks repeat every period so the flight loops
                            // without a pop. z is measured from the near plane.
                            const z0 = z - zNear
                            const mounts = [
                                { x: -860, z: 70, sx: 260, sz: 110, lift: 280 },
                                { x: -760, z: 95, sx: 90, sz: 48, lift: 170 },
                                { x: -260, z: 210, sx: 300, sz: 130, lift: 460 },
                                { x: -90, z: 235, sx: 80, sz: 42, lift: 210 },
                                { x: 380, z: 130, sx: 240, sz: 100, lift: 340 },
                                { x: 520, z: 155, sx: 70, sz: 36, lift: 150 },
                                { x: 920, z: 300, sx: 320, sz: 140, lift: 540 },
                                { x: 1040, z: 325, sx: 90, sz: 44, lift: 180 },
                                { x: 60, z: 390, sx: 200, sz: 90, lift: 260 }
                            ]
                            let y = 0
                            for (let i = 0; i < mounts.length; i++) {
                                const m = mounts[i]
                                const dx = (x - m.x) / m.sx
                                const dz = wrapDist(z0, m.z, period) / m.sz
                                y += Math.exp(-(dx * dx + dz * dz)) * m.lift
                            }
                            const ang = z0 / period * Math.PI * 2
                            const lakeA = Math.sin(ang) > 0.45 && Math.abs(x + 500) < 110
                            const lakeB = Math.sin(ang * 2 + 0.7) > 0.55 && Math.abs(x - 640) < 90
                            if ((lakeA || lakeB) && y < 40)
                                return { y: waterY, water: true }
                            return { y: y, water: false }
                        }

                        function project(x, y, z) {
                            const s = focal / Math.max(z, 1)
                            return [width * 0.5 + x * s, horizon + (camH - y) * s]
                        }

                        function fade(z) {
                            const t = (z - zNear) / period
                            return 0.07 + (1 - t) * 0.32
                        }

                        const ground = []
                        const peaks = []
                        const wet = []
                        for (let r = 0; r < rows; r++) {
                            const z = viewZ(r)
                            ground[r] = { z: z }
                            peaks[r] = []
                            wet[r] = []
                            for (let c = 0; c < cols; c++) {
                                const x = -halfW + c * (2 * halfW / (cols - 1))
                                const s = sample(x, z)
                                peaks[r][c] = project(x, s.y, z)
                                wet[r][c] = s.water
                            }
                        }

                        function linked(row, next) {
                            if (next === undefined)
                                return false
                            const gap = ground[row].z - ground[next].z
                            return gap > 0 && gap < zStep * 1.6
                        }

                        const order = []
                        for (let r = 0; r < rows; r++)
                            order.push(r)
                        order.sort((a, b) => ground[b].z - ground[a].z)

                        ctx.strokeStyle = "#F4F4F4"
                        for (let i = 0; i < order.length; i++) {
                            const row = order[i]
                            const z = ground[row].z
                            const next = i + 1 < order.length ? order[i + 1] : undefined
                            ctx.globalAlpha = fade(z)
                            ctx.beginPath()
                            let drawing = false
                            for (let c = 0; c < cols; c++) {
                                if (wet[row][c]) {
                                    drawing = false
                                    continue
                                }
                                if (!drawing) {
                                    ctx.moveTo(peaks[row][c][0], peaks[row][c][1])
                                    drawing = true
                                } else {
                                    ctx.lineTo(peaks[row][c][0], peaks[row][c][1])
                                }
                            }
                            ctx.stroke()
                            if (!linked(row, next))
                                continue
                            ctx.beginPath()
                            for (let c = 0; c < cols; c++) {
                                if (wet[row][c] && wet[next][c])
                                    continue
                                ctx.moveTo(peaks[row][c][0], peaks[row][c][1])
                                ctx.lineTo(peaks[next][c][0], peaks[next][c][1])
                            }
                            ctx.stroke()
                        }

                        ctx.fillStyle = "#1C4E66"
                        ctx.strokeStyle = "#8EC8E0"
                        for (let i = 0; i < order.length; i++) {
                            const row = order[i]
                            const next = i + 1 < order.length ? order[i + 1] : undefined
                            if (!linked(row, next))
                                continue
                            const z = ground[row].z
                            ctx.globalAlpha = 0.28 + fade(z) * 0.35
                            for (let c = 0; c < cols - 1; c++) {
                                if (!wet[row][c] || !wet[row][c + 1] || !wet[next][c] || !wet[next][c + 1])
                                    continue
                                ctx.beginPath()
                                ctx.moveTo(peaks[row][c][0], peaks[row][c][1])
                                ctx.lineTo(peaks[row][c + 1][0], peaks[row][c + 1][1])
                                ctx.lineTo(peaks[next][c + 1][0], peaks[next][c + 1][1])
                                ctx.lineTo(peaks[next][c][0], peaks[next][c][1])
                                ctx.closePath()
                                ctx.fill()
                            }
                            ctx.globalAlpha = fade(z) * 0.9
                            ctx.beginPath()
                            for (let c = 0; c < cols; c++) {
                                if (!wet[row][c])
                                    continue
                                if (c + 1 < cols && wet[row][c + 1]) {
                                    ctx.moveTo(peaks[row][c][0], peaks[row][c][1])
                                    ctx.lineTo(peaks[row][c + 1][0], peaks[row][c + 1][1])
                                }
                                if (wet[next][c]) {
                                    ctx.moveTo(peaks[row][c][0], peaks[row][c][1])
                                    ctx.lineTo(peaks[next][c][0], peaks[next][c][1])
                                }
                            }
                            ctx.stroke()
                        }

                        ctx.globalAlpha = 1
                    }
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                }

            }

            Column {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.leftMargin: 40
                anchors.topMargin: 28
                width: Math.min(360, parent.width * 0.32)
                spacing: 18
                z: 5

                Rectangle {
                    width: 28
                    height: 2
                    color: page.yellow
                }
                Label {
                    text: "One picture\nfor every sensor."
                    color: page.ink
                    font.pixelSize: 40
                    font.weight: Font.Medium
                    lineHeight: 0.95
                    lineHeightMode: Text.ProportionalHeight
                    wrapMode: Text.WordWrap
                    width: parent.width
                }
                Label {
                    text: "Cameras, tracks, and vehicles, brought into a single view."
                    color: page.muted
                    font.pixelSize: 15
                    wrapMode: Text.WordWrap
                    width: parent.width
                }
            }

            Item {
                id: panel
                width: Math.min(360, parent.width * 0.32)
                height: form.implicitHeight + 28
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.horizontalCenterOffset: parent.width * 0.2
                anchors.verticalCenter: parent.verticalCenter
                z: 4
                clip: true

                ShaderEffectSource {
                    id: frostSource
                    anchors.fill: parent
                    sourceItem: backdrop
                    live: true
                    smooth: true
                    sourceRect: {
                        const origin = panel.mapToItem(backdrop, 0, 0)
                        return Qt.rect(origin.x, origin.y, panel.width, panel.height)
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
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 2
                    color: page.yellow
                }
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: "#8EA4B8"
                    border.width: 1
                }

                Rectangle { x: 7; y: 7; width: 16; height: 1; color: page.yellow }
                Rectangle { x: 7; y: 7; width: 1; height: 16; color: page.yellow }
                Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.rightMargin: 7; anchors.topMargin: 7; width: 16; height: 1; color: page.yellow }
                Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.rightMargin: 7; anchors.topMargin: 7; width: 1; height: 16; color: page.yellow }
                Rectangle { anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.leftMargin: 7; anchors.bottomMargin: 7; width: 16; height: 1; color: page.yellow }
                Rectangle { anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.leftMargin: 7; anchors.bottomMargin: 7; width: 1; height: 16; color: page.yellow }
                Rectangle { anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.rightMargin: 7; anchors.bottomMargin: 7; width: 16; height: 1; color: page.yellow }
                Rectangle { anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.rightMargin: 7; anchors.bottomMargin: 7; width: 1; height: 16; color: page.yellow }

                ColumnLayout {
                    id: form
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 20
                    anchors.topMargin: 18
                    spacing: 14

                    ColumnLayout {
                        spacing: 8
                        Layout.fillWidth: true

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                color: page.yellow
                            }
                            Label {
                                text: "GROUND CONTROL"
                                color: page.yellow
                                font.pixelSize: 11
                                font.letterSpacing: 1.5
                            }
                            Item { Layout.fillWidth: true }
                            Label {
                                text: "SECURE"
                                color: "#8EA4B8"
                                font.pixelSize: 10
                                font.letterSpacing: 1.4
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1
                            color: "#8EA4B840"
                        }
                        Label {
                            text: "OPERATOR ACCESS"
                            color: page.ink
                            font.pixelSize: 18
                            font.weight: Font.Medium
                            font.letterSpacing: 1.2
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Label {
                            text: "USERNAME"
                            color: "#8EA4B8"
                            font.pixelSize: 10
                            font.letterSpacing: 1.4
                        }
                        TextField {
                            id: emailInput
                            Layout.fillWidth: true
                            Layout.preferredHeight: 38
                            placeholderText: "Operator id"
                            placeholderTextColor: page.faint
                            color: page.ink
                            leftPadding: 12
                            font.pixelSize: 14
                            selectByMouse: true
                            background: Rectangle {
                                color: "#070B1066"
                                border.width: 1
                                border.color: emailInput.activeFocus ? page.yellow : "#6A7C8C"
                                Rectangle {
                                    width: 2
                                    height: parent.height
                                    color: emailInput.activeFocus ? page.yellow : "#6A7C8C"
                                }
                            }
                            onAccepted: passwordInput.forceActiveFocus()
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Label {
                            text: "PASSWORD"
                            color: "#8EA4B8"
                            font.pixelSize: 10
                            font.letterSpacing: 1.4
                        }
                        TextField {
                            id: passwordInput
                            Layout.fillWidth: true
                            Layout.preferredHeight: 38
                            placeholderText: "Enter password"
                            echoMode: TextInput.Password
                            passwordCharacter: "●"
                            placeholderTextColor: page.faint
                            color: page.ink
                            leftPadding: 12
                            font.pixelSize: 14
                            selectByMouse: true
                            background: Rectangle {
                                color: "#070B1066"
                                border.width: 1
                                border.color: passwordInput.activeFocus ? page.yellow : "#6A7C8C"
                                Rectangle {
                                    width: 2
                                    height: parent.height
                                    color: passwordInput.activeFocus ? page.yellow : "#6A7C8C"
                                }
                            }
                            onAccepted: page.authenticate()
                        }
                    }

                    Button {
                        id: login
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        Layout.topMargin: 4
                        text: "SIGN IN"
                        enabled: emailInput.text.length > 0 && passwordInput.text.length > 0
                        onClicked: page.authenticate()

                        contentItem: Text {
                            text: login.text
                            color: login.enabled ? "#111111" : "#5C5C5C"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.6
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: !login.enabled ? "#1A1A1A" : login.pressed ? "#C4EE30" : login.hovered ? "#E4FF6A" : page.yellow
                        }
                    }

                    Label {
                        text: "AUTHORIZED PERSONNEL ONLY"
                        color: page.faint
                        font.pixelSize: 10
                        font.letterSpacing: 1.1
                        Layout.alignment: Qt.AlignHCenter
                    }

                    LoginState {
                        id: loginState
                        Layout.fillWidth: true
                        authIsReady: page.authIsReady
                    }
                }
            }
        }

    }

    Connections {
        target: loginManager
        function onReady(map) {
            if (!map.found) {
                loginState.error(map.what)
                return
            }
            loginState.sucess(map.name, map.letter)
        }
    }
}
