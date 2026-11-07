import QtQuick
import QtQuick.Controls

Item {
    id: canvas

    property bool lightMode: false
    property color gridColor: "#F4F4F4"
    property color toolFill: "#10161C"
    property color toolBorder: "#8EA4B8"
    property color toolMark: "#D6FF3F"
    property color ink: "#F4F4F4"

    property real cameraX: 0
    property real cameraY: 0
    property real zoom: 1
    readonly property real minZoom: 0.35
    readonly property real maxZoom: 2.5
    property int nextZ: 0

    clip: true

    function zoomAt(sx, sy, factor) {
        const next = Math.max(minZoom, Math.min(maxZoom, zoom * factor))
        if (next === zoom)
            return
        const worldX = cameraX + (sx - width / 2) / zoom
        const worldY = cameraY + (sy - height / 2) / zoom
        zoom = next
        cameraX = worldX - (sx - width / 2) / zoom
        cameraY = worldY - (sy - height / 2) / zoom
    }

    function place(moduleId, moduleName) {
        nextZ += 1
        const slot = placed.count
        placed.append({
            moduleId: moduleId,
            moduleName: moduleName,
            worldX: cameraX + ((slot % 3) - 1) * 56,
            worldY: cameraY + (Math.floor(slot / 3) % 3) * 40,
            zOrder: nextZ
        })
    }

    function moveWidget(index, worldX, worldY) {
        if (index < 0 || index >= placed.count)
            return
        placed.setProperty(index, "worldX", worldX)
        placed.setProperty(index, "worldY", worldY)
    }

    function raiseWidget(index) {
        if (index < 0 || index >= placed.count)
            return
        nextZ += 1
        placed.setProperty(index, "zOrder", nextZ)
    }

    function removeWidget(index) {
        if (index < 0 || index >= placed.count)
            return
        placed.remove(index)
    }

    function latticeStep() {
        let step = 28 * zoom
        while (step < 18)
            step *= 2
        while (step > 52)
            step *= 0.5
        return step
    }

    Canvas {
        id: dots
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            if (canvas.width < 2 || canvas.height < 2)
                return
            const step = canvas.latticeStep()
            const worldStep = step / canvas.zoom
            const left = canvas.cameraX - canvas.width / 2 / canvas.zoom
            const top = canvas.cameraY - canvas.height / 2 / canvas.zoom
            const right = canvas.cameraX + canvas.width / 2 / canvas.zoom
            const bottom = canvas.cameraY + canvas.height / 2 / canvas.zoom
            const startX = Math.floor(left / worldStep) * worldStep
            const startY = Math.floor(top / worldStep) * worldStep
            ctx.fillStyle = canvas.gridColor
            ctx.globalAlpha = canvas.lightMode ? 0.45 : 0.38
            const mark = canvas.zoom > 1.4 ? 2 : 1.4
            for (let wy = startY; wy <= bottom + worldStep * 0.01; wy += worldStep) {
                const sy = canvas.height / 2 + (wy - canvas.cameraY) * canvas.zoom
                for (let wx = startX; wx <= right + worldStep * 0.01; wx += worldStep) {
                    const sx = canvas.width / 2 + (wx - canvas.cameraX) * canvas.zoom
                    ctx.fillRect(sx, sy, mark, mark)
                }
            }
        }
    }

    MouseArea {
        id: pan
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property real lastX: 0
        property real lastY: 0
        onPressed: (mouse) => {
            lastX = mouse.x
            lastY = mouse.y
        }
        onPositionChanged: (mouse) => {
            if (!pressed)
                return
            canvas.cameraX -= (mouse.x - lastX) / canvas.zoom
            canvas.cameraY -= (mouse.y - lastY) / canvas.zoom
            lastX = mouse.x
            lastY = mouse.y
        }
    }

    ListModel {
        id: placed
    }

    Repeater {
        model: placed
        delegate: CanvasWidget {
            canvasItem: canvas
            cameraX: canvas.cameraX
            cameraY: canvas.cameraY
            viewWidth: canvas.width
            viewHeight: canvas.height
            zoom: canvas.zoom
            lightMode: canvas.lightMode
            toolFill: canvas.toolFill
            toolBorder: canvas.toolBorder
            toolMark: canvas.toolMark
            ink: canvas.ink
        }
    }

    Column {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 16
        spacing: 6
        z: 1000

        Button {
            id: zoomInButton
            implicitWidth: 36
            implicitHeight: 36
            padding: 0
            flat: true
            hoverEnabled: true
            onClicked: canvas.zoomAt(canvas.width / 2, canvas.height / 2, 1.2)
            background: Rectangle {
                color: canvas.toolFill
                border.color: zoomInButton.hovered ? canvas.toolMark : canvas.toolBorder
                border.width: 1
            }
            contentItem: Text {
                text: "+"
                color: canvas.toolMark
                font.pixelSize: 18
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Button {
            id: zoomOutButton
            implicitWidth: 36
            implicitHeight: 36
            padding: 0
            flat: true
            hoverEnabled: true
            onClicked: canvas.zoomAt(canvas.width / 2, canvas.height / 2, 1 / 1.2)
            background: Rectangle {
                color: canvas.toolFill
                border.color: zoomOutButton.hovered ? canvas.toolMark : canvas.toolBorder
                border.width: 1
            }
            contentItem: Text {
                text: "−"
                color: canvas.toolMark
                font.pixelSize: 18
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    WheelHandler {
        onWheel: (event) => {
            let delta = event.angleDelta.y
            if (delta === 0)
                delta = event.pixelDelta.y
            if (delta === 0)
                return
            canvas.zoomAt(event.x, event.y, Math.pow(1.08, delta / 120))
        }
    }

    onCameraXChanged: dots.requestPaint()
    onCameraYChanged: dots.requestPaint()
    onZoomChanged: dots.requestPaint()
    onWidthChanged: dots.requestPaint()
    onHeightChanged: dots.requestPaint()
    onGridColorChanged: dots.requestPaint()
    onLightModeChanged: dots.requestPaint()
}
