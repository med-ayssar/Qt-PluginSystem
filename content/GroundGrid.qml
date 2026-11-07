import QtQuick

Canvas {
    id: grid

    property real flightPhase: 0
    property color lineColor: "#F4F4F4"
    property bool moving: true
    // 0 looks along the valley. 1 is a 90 degree pitch covering the view.
    property real pitch: 0
    // 0 draws lines. 1 draws dots at the same crossings.
    property real dots: 0
    // When pinned, flightPhase stays on the value set by the parent.
    property bool phasePinned: false

    NumberAnimation {
        target: grid
        property: "flightPhase"
        from: 0
        to: 1
        duration: 14000
        loops: Animation.Infinite
        running: grid.moving && !grid.phasePinned
    }

    onFlightPhaseChanged: requestPaint()
    onPitchChanged: requestPaint()
    onDotsChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.lineWidth = 1
        ctx.strokeStyle = grid.lineColor

        const zoom = 5
        const cols = 28
        const rows = 22
        const zNear = 28
        const zStep = 16
        const period = rows * zStep
        const scroll = grid.flightPhase * period
        const halfW = 240 * zoom
        const horizon = height * 0.22
        const focal = Math.min(width, height) * 0.92 / zoom
        const camH = 34 * zoom * zoom

        function viewZ(i) {
            let z = zNear + i * zStep - scroll
            if (z < zNear)
                z += period
            return z
        }

        const step = Math.max(width / (cols - 1), height / (rows - 1))
        const originX = (width - (cols - 1) * step) * 0.5
        const originY = (height - (rows - 1) * step) * 0.5

        function project(x, z, c, r) {
            const s = focal / Math.max(z, 1)
            const ox = width * 0.5 + x * s
            const oy = horizon + camH * s
            const fx = originX + c * step
            const fy = originY + r * step
            const t = grid.pitch
            return [ox + (fx - ox) * t, oy + (fy - oy) * t]
        }

        function fade(z) {
            const t = (z - zNear) / period
            return 0.08 + (1 - t) * 0.3
        }

        const lines = []
        for (let r = 0; r < rows; r++) {
            const z = viewZ(r)
            const pts = []
            for (let c = 0; c < cols; c++) {
                const x = -halfW + c * (2 * halfW / (cols - 1))
                pts.push(project(x, z, c, r))
            }
            lines.push({ z: z, pts: pts })
        }
        lines.sort(function(a, b) { return b.z - a.z })

        for (let i = 0; i < lines.length; i++) {
            const row = lines[i]
            const next = i + 1 < lines.length ? lines[i + 1] : undefined
            const depthA = fade(row.z)
            const lineAlpha = (depthA + (0.72 - depthA) * grid.pitch) * (1 - grid.dots)
            if (lineAlpha > 0.02) {
                ctx.globalAlpha = lineAlpha
                ctx.beginPath()
                ctx.moveTo(row.pts[0][0], row.pts[0][1])
                for (let c = 1; c < cols; c++)
                    ctx.lineTo(row.pts[c][0], row.pts[c][1])
                ctx.stroke()
                if (next !== undefined) {
                    const gap = row.z - next.z
                    if (gap > 0 && gap < zStep * 1.6) {
                        ctx.beginPath()
                        for (let c = 0; c < cols; c++) {
                            ctx.moveTo(row.pts[c][0], row.pts[c][1])
                            ctx.lineTo(next.pts[c][0], next.pts[c][1])
                        }
                        ctx.stroke()
                    }
                }
            }
            if (grid.dots > 0.02) {
                ctx.fillStyle = grid.lineColor
                ctx.globalAlpha = (0.4 + 0.55 * grid.pitch) * grid.dots
                const radius = 1.4 + 1.5 * grid.dots
                for (let c = 0; c < cols; c++) {
                    ctx.beginPath()
                    ctx.arc(row.pts[c][0], row.pts[c][1], radius, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
        }
        ctx.globalAlpha = 1
    }
}
