import QtQuick
import QtQuick.Controls

Item {
    id: jet

    property bool lightMode: false
    property color toolFill: "#10161C"
    property color toolBorder: "#8EA4B8"
    property color toolMark: "#D6FF3F"
    property color ink: "#F4F4F4"
    property real yaw: 0.28

    readonly property bool showingLeft: yaw < -0.9
    readonly property bool showingRight: yaw > 0.9
    readonly property string sideLabel: showingLeft ? "LEFT SIDE" : (showingRight ? "RIGHT SIDE" : "CENTER")
    readonly property color activeText: lightMode ? "#F4F7FA" : "#10161C"

    function showLeft() { yaw = -1.35 }
    function showRight() { yaw = 1.35 }

    Behavior on yaw {
        NumberAnimation {
            duration: 720
            easing.type: Easing.InOutCubic
        }
    }

    onYawChanged: viewport.requestPaint()
    onLightModeChanged: viewport.requestPaint()

    Item {
        id: viewportHost
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: controls.top

        Rectangle {
            anchors.fill: parent
            color: jet.lightMode ? "#D7E0E8" : "#05080C"
        }

            Canvas {
                id: viewport
                anchors.fill: parent

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                Component.onCompleted: requestPaint()

                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    const w = width
                    const h = height
                    const cx = w * 0.5
                    const cy0 = h * 0.56
                    const focal = 4.2
                    const pixels = Math.min(w, h) * 0.42
                    const eye = [0, 0.85, 5.5]
                    const target = [0, 0.02, 0.15]
                    const cyaw = Math.cos(jet.yaw)
                    const syaw = Math.sin(jet.yaw)

                    function hypot3(v) {
                        return Math.hypot(v[0], v[1], v[2]) || 1
                    }
                    function nrm(v) {
                        const length = hypot3(v)
                        return [v[0] / length, v[1] / length, v[2] / length]
                    }
                    function cross(a, b) {
                        return [
                            a[1] * b[2] - a[2] * b[1],
                            a[2] * b[0] - a[0] * b[2],
                            a[0] * b[1] - a[1] * b[0]
                        ]
                    }
                    const forward = nrm([target[0] - eye[0], target[1] - eye[1], target[2] - eye[2]])
                    const right = nrm(cross(forward, [0, 1, 0]))
                    const up = cross(right, forward)

                    function viewPoint(x, y, z) {
                        const x1 = x * cyaw - z * syaw
                        const z1 = x * syaw + z * cyaw
                        const d = [x1 - eye[0], y - eye[1], z1 - eye[2]]
                        return [
                            d[0] * right[0] + d[1] * right[1] + d[2] * right[2],
                            d[0] * up[0] + d[1] * up[1] + d[2] * up[2],
                            d[0] * forward[0] + d[1] * forward[1] + d[2] * forward[2]
                        ]
                    }

                    function rgb(hex, light) {
                        const scale = Math.max(0.22, Math.min(1, light))
                        const r = Math.round(((hex >> 16) & 255) * scale)
                        const g = Math.round(((hex >> 8) & 255) * scale)
                        const b = Math.round((hex & 255) * scale)
                        return "rgb(" + r + "," + g + "," + b + ")"
                    }

                    const metal = jet.lightMode ? 0x24323C : 0xC5D0DA
                    const canopy = 0x9BB6FF
                    const exhaust = 0xD6FF3F
                    const nozzle = 0x1A222A
                    const draw = []

                    function addFace(worldPts, hex) {
                        const viewed = []
                        for (let i = 0; i < worldPts.length; ++i)
                            viewed.push(viewPoint(worldPts[i][0], worldPts[i][1], worldPts[i][2]))
                        const a = viewed[0]
                        const b = viewed[1]
                        const c = viewed[2]
                        const ux = b[0] - a[0]
                        const uy = b[1] - a[1]
                        const uz = b[2] - a[2]
                        const vx = c[0] - a[0]
                        const vy = c[1] - a[1]
                        const vz = c[2] - a[2]
                        let nx = uy * vz - uz * vy
                        let ny = uz * vx - ux * vz
                        let nz = ux * vy - uy * vx
                        const nl = Math.hypot(nx, ny, nz) || 1
                        nx /= nl
                        ny /= nl
                        nz /= nl
                        if (nz > 0.04)
                            return
                        let depth = 0
                        const screen = []
                        for (let i = 0; i < viewed.length; ++i) {
                            const p = viewed[i]
                            depth += p[2]
                            const f = focal / Math.max(0.35, p[2])
                            screen.push([cx + p[0] * f * pixels, cy0 - p[1] * f * pixels])
                        }
                        depth /= viewed.length
                        const light = 0.28 + Math.max(0, -nz) * 0.9 + Math.max(0, ny) * 0.1
                        draw.push({ screen: screen, depth: depth, color: rgb(hex, light) })
                    }

                    function ring(hw, yb, yt, z) {
                        const mid = (yt + yb) / 2
                        return [
                            [0, yt, z],
                            [hw, mid + (yt - mid) * 0.25, z],
                            [hw * 0.55, yb, z],
                            [0, yb, z],
                            [-hw * 0.55, yb, z],
                            [-hw, mid + (yt - mid) * 0.25, z]
                        ]
                    }

                    function addWing(sign, rootX, tipX, tipX2, rootX2, y, z0, z1, z2, z3, drop) {
                        const top = [
                            [sign * rootX, y, z0],
                            [sign * tipX, y - 0.03, z1],
                            [sign * tipX2, y - 0.04, z2],
                            [sign * rootX2, y - 0.02, z3]
                        ]
                        if (sign < 0)
                            top.reverse()
                        const bot = []
                        for (let i = top.length - 1; i >= 0; --i)
                            bot.push([top[i][0], top[i][1] - drop, top[i][2]])
                        addFace(top, metal)
                        addFace(bot, metal)
                    }

                    function addBox(x0, x1, y0, y1, z0, z1, hex) {
                        addFace([[x0, y0, z1], [x1, y0, z1], [x1, y1, z1], [x0, y1, z1]], hex)
                        addFace([[x1, y0, z0], [x0, y0, z0], [x0, y1, z0], [x1, y1, z0]], hex)
                        addFace([[x0, y1, z1], [x1, y1, z1], [x1, y1, z0], [x0, y1, z0]], hex)
                        addFace([[x0, y0, z0], [x1, y0, z0], [x1, y0, z1], [x0, y0, z1]], hex)
                        addFace([[x1, y0, z1], [x1, y0, z0], [x1, y1, z0], [x1, y1, z1]], hex)
                        addFace([[x0, y0, z0], [x0, y0, z1], [x0, y1, z1], [x0, y1, z0]], hex)
                    }

                    const sections = [
                        [0.02, 0.00, 0.04, 2.20],
                        [0.10, -0.06, 0.10, 1.62],
                        [0.16, -0.10, 0.18, 1.05],
                        [0.18, -0.12, 0.22, 0.45],
                        [0.18, -0.14, 0.16, -0.20],
                        [0.14, -0.12, 0.14, -0.90],
                        [0.10, -0.08, 0.11, -1.50],
                        [0.07, -0.05, 0.07, -1.95]
                    ]
                    for (let s = 0; s < sections.length - 1; ++s) {
                        const a = ring(sections[s][0], sections[s][1], sections[s][2], sections[s][3])
                        const b = ring(sections[s + 1][0], sections[s + 1][1], sections[s + 1][2], sections[s + 1][3])
                        for (let i = 0; i < 6; ++i) {
                            const j = (i + 1) % 6
                            addFace([a[i], a[j], b[j], b[i]], metal)
                        }
                    }
                    const nose = ring(sections[0][0], sections[0][1], sections[0][2], sections[0][3])
                    const tail = ring(sections[7][0], sections[7][1], sections[7][2], sections[7][3])
                    const noseCap = nose.slice().reverse()
                    addFace(noseCap, metal)
                    addFace(tail, metal)

                    addWing(1, 0.16, 1.72, 1.36, 0.18, 0.05, 0.62, -0.02, -0.46, -0.18, 0.055)
                    addWing(-1, 0.16, 1.72, 1.36, 0.18, 0.05, 0.62, -0.02, -0.46, -0.18, 0.055)
                    addWing(1, 0.08, 0.58, 0.48, 0.08, 0.09, -1.02, -1.20, -1.46, -1.36, 0.04)
                    addWing(-1, 0.08, 0.58, 0.48, 0.08, 0.09, -1.02, -1.20, -1.46, -1.36, 0.04)

                    addBox(-0.035, 0.035, 0.12, 0.88, -1.52, -0.78, metal)
                    addBox(-0.09, 0.09, 0.16, 0.40, 0.48, 1.02, canopy)
                    for (let n = 0; n < 2; ++n) {
                        const x = n === 0 ? -0.15 : 0.15
                        addBox(x - 0.07, x + 0.07, -0.05, 0.07, -2.18, -1.82, nozzle)
                        addFace([
                            [x - 0.04, -0.02, -2.19],
                            [x - 0.04, 0.04, -2.19],
                            [x + 0.04, 0.04, -2.19],
                            [x + 0.04, -0.02, -2.19]
                        ], exhaust)
                    }

                    draw.sort((p, q) => q.depth - p.depth)

                    ctx.strokeStyle = jet.lightMode ? "rgba(26,26,26,0.14)" : "rgba(214,255,63,0.14)"
                    ctx.lineWidth = 1
                    const gap = 32
                    ctx.beginPath()
                    for (let gx = gap; gx < w; gx += gap) {
                        ctx.moveTo(gx, 0)
                        ctx.lineTo(gx, h)
                    }
                    for (let gy = gap; gy < h; gy += gap) {
                        ctx.moveTo(0, gy)
                        ctx.lineTo(w, gy)
                    }
                    ctx.stroke()

                    ctx.save()
                    ctx.translate(w * 0.5, h * 0.82)
                    ctx.scale(Math.max(48, w * 0.22), Math.max(8, h * 0.045))
                    ctx.fillStyle = jet.lightMode ? "rgba(20, 28, 36, 0.16)" : "rgba(0, 0, 0, 0.4)"
                    ctx.beginPath()
                    ctx.arc(0, 0, 1, 0, Math.PI * 2)
                    ctx.fill()
                    ctx.restore()

                    const edge = jet.lightMode ? "rgba(18, 24, 30, 0.55)" : "rgba(6, 10, 14, 0.65)"
                    for (let i = 0; i < draw.length; ++i) {
                        const face = draw[i]
                        ctx.beginPath()
                        ctx.moveTo(face.screen[0][0], face.screen[0][1])
                        for (let p = 1; p < face.screen.length; ++p)
                            ctx.lineTo(face.screen[p][0], face.screen[p][1])
                        ctx.closePath()
                        ctx.fillStyle = face.color
                        ctx.fill()
                        ctx.lineWidth = 1
                        ctx.strokeStyle = edge
                        ctx.stroke()
                    }

                    ctx.strokeStyle = jet.lightMode ? "#1A1A1A" : "#D6FF3F"
                    ctx.globalAlpha = 0.85
                    ctx.beginPath()
                    ctx.moveTo(cx - 18, cy0)
                    ctx.lineTo(cx - 6, cy0)
                    ctx.moveTo(cx + 6, cy0)
                    ctx.lineTo(cx + 18, cy0)
                    ctx.moveTo(cx, cy0 - 18)
                    ctx.lineTo(cx, cy0 - 6)
                    ctx.moveTo(cx, cy0 + 6)
                    ctx.lineTo(cx, cy0 + 18)
                    ctx.stroke()
                    ctx.globalAlpha = 1
                }
            }

            Text {
                x: 8
                y: 6
                text: "ATTITUDE"
                color: jet.toolMark
                font.pixelSize: 9
                font.letterSpacing: 1.3
            }

            Text {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 6
                text: jet.sideLabel
                color: jet.ink
                font.pixelSize: 9
                font.letterSpacing: 1.2
            }
        }

    Item {
        id: controls
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 40

        Row {
            anchors.centerIn: parent
            spacing: 8

                Button {
                    id: leftButton
                    implicitWidth: 84
                    implicitHeight: 28
                    padding: 0
                    flat: true
                    hoverEnabled: true
                    onClicked: jet.showLeft()
                    background: Rectangle {
                        color: jet.showingLeft || leftButton.down ? jet.toolMark : "transparent"
                        border.color: jet.toolMark
                        border.width: 1
                    }
                    contentItem: Text {
                        text: "LEFT"
                        color: jet.showingLeft || leftButton.down ? jet.activeText : jet.toolMark
                        font.pixelSize: 11
                        font.letterSpacing: 1.1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Text {
                    width: 88
                    height: 28
                    text: "YAW " + jet.yaw.toFixed(2)
                    color: jet.ink
                    font.pixelSize: 10
                    font.letterSpacing: 1.1
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Button {
                    id: rightButton
                    implicitWidth: 84
                    implicitHeight: 28
                    padding: 0
                    flat: true
                    hoverEnabled: true
                    onClicked: jet.showRight()
                    background: Rectangle {
                        color: jet.showingRight || rightButton.down ? jet.toolMark : "transparent"
                        border.color: jet.toolMark
                        border.width: 1
                    }
                    contentItem: Text {
                        text: "RIGHT"
                        color: jet.showingRight || rightButton.down ? jet.activeText : jet.toolMark
                        font.pixelSize: 11
                        font.letterSpacing: 1.1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
