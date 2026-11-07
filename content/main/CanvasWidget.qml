import QtQuick
import QtQuick.Controls

Rectangle {
    id: widget

    required property int index
    required property string moduleId
    required property string moduleName
    required property real worldX
    required property real worldY
    required property real zOrder

    property Item canvasItem
    property real cameraX: 0
    property real cameraY: 0
    property real viewWidth: 0
    property real viewHeight: 0
    property real zoom: 1
    property bool lightMode: false
    property color toolFill: "#10161C"
    property color toolBorder: "#8EA4B8"
    property color toolMark: "#D6FF3F"
    property color ink: "#F4F4F4"

    property real frameWidth: 460
    property real frameHeight: 360
    readonly property real minFrameWidth: 320
    readonly property real minFrameHeight: 260
    readonly property color frameColor: lightMode ? toolFill : "#070B10"
    readonly property color frameLine: lightMode ? "#1A1A1A" : "#24362C"
    readonly property color headerColor: lightMode ? "#F3F6F8" : "#0C1210"
    readonly property string trackCode: (index + 1).toString().padStart(2, "0")

    x: viewWidth / 2 + (worldX - cameraX) * zoom - width / 2
    y: viewHeight / 2 + (worldY - cameraY) * zoom - height / 2
    width: frameWidth
    height: frameHeight
    z: zOrder
    color: frameColor
    border.color: frameLine
    border.width: 1
    clip: true
    opacity: 0

    Behavior on opacity {
        NumberAnimation { duration: 140 }
    }
    Component.onCompleted: opacity = 1

    function resizeFrom(anchorLeft, anchorTop, anchorRight, anchorBottom, leftEdge, rightEdge, topEdge, bottomEdge, point) {
        let left = anchorLeft
        let right = anchorRight
        let top = anchorTop
        let bottom = anchorBottom
        if (leftEdge)
            left = point.x
        if (rightEdge)
            right = point.x
        if (topEdge)
            top = point.y
        if (bottomEdge)
            bottom = point.y
        let nextWidth = Math.max(minFrameWidth, right - left)
        let nextHeight = Math.max(minFrameHeight, bottom - top)
        if (leftEdge)
            left = right - nextWidth
        else
            right = left + nextWidth
        if (topEdge)
            top = bottom - nextHeight
        else
            bottom = top + nextHeight
        frameWidth = nextWidth
        frameHeight = nextHeight
        if (!canvasItem)
            return
        const scale = zoom > 0 ? zoom : 1
        canvasItem.moveWidget(index,
                               cameraX + ((left + right) / 2 - viewWidth / 2) / scale,
                               cameraY + ((top + bottom) / 2 - viewHeight / 2) / scale)
    }

    MouseArea {
        id: dragArea
        anchors.fill: parent
        z: 0
        hoverEnabled: true
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property real originWorldX: 0
        property real originWorldY: 0
        property real originX: 0
        property real originY: 0
        onPressed: (mouse) => {
            if (!widget.canvasItem)
                return
            widget.canvasItem.raiseWidget(widget.index)
            originWorldX = widget.worldX
            originWorldY = widget.worldY
            const point = mapToItem(widget.canvasItem, mouse.x, mouse.y)
            originX = point.x
            originY = point.y
        }
        onPositionChanged: (mouse) => {
            if (!pressed || !widget.canvasItem)
                return
            const point = mapToItem(widget.canvasItem, mouse.x, mouse.y)
            const scale = widget.zoom > 0 ? widget.zoom : 1
            widget.canvasItem.moveWidget(widget.index,
                                          originWorldX + (point.x - originX) / scale,
                                          originWorldY + (point.y - originY) / scale)
        }
    }

    Rectangle {
        id: titleBar
        z: 2
        width: parent.width
        height: 32
        color: widget.headerColor

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: widget.frameLine
        }

        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: 72
            height: 2
            color: widget.toolMark
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: 18
            text: widget.trackCode
            color: widget.toolMark
            font.pixelSize: 11
            font.letterSpacing: 1.4
            font.bold: true
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: 42
            width: titleBar.width - 120
            text: widget.moduleName.toUpperCase()
            color: widget.ink
            font.pixelSize: 11
            font.letterSpacing: 1.6
            elide: Text.ElideRight
        }

        Row {
            anchors.right: closeButton.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 4
            spacing: 6

            Rectangle {
                width: 6
                height: 6
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                color: widget.toolMark
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "LIVE"
                color: widget.toolMark
                font.pixelSize: 9
                font.letterSpacing: 1.2
            }
        }

        Item {
            id: closeButton
            z: 3
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            height: 32

            Rectangle {
                anchors.centerIn: parent
                width: 16
                height: 16
                color: "transparent"
                border.color: closeArea.containsMouse ? widget.toolMark : widget.frameLine
                border.width: 1

                Rectangle {
                    anchors.centerIn: parent
                    width: 8
                    height: 1
                    rotation: 45
                    color: closeArea.containsMouse ? widget.toolMark : widget.ink
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 8
                    height: 1
                    rotation: -45
                    color: closeArea.containsMouse ? widget.toolMark : widget.ink
                }
            }

            MouseArea {
                id: closeArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (widget.canvasItem)
                        widget.canvasItem.removeWidget(widget.index)
                }
            }
        }
    }

    Loader {
        id: bodyLoader
        z: 1
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 8
        sourceComponent: {
            if (widget.moduleId === "fighter")
                return fighterComp
            if (widget.moduleId === "scan")
                return scanComp
            return unknownComp
        }
    }

    component ResizeHandle: MouseArea {
        property bool leftEdge: false
        property bool rightEdge: false
        property bool topEdge: false
        property bool bottomEdge: false
        property real anchorLeft: 0
        property real anchorTop: 0
        property real anchorRight: 0
        property real anchorBottom: 0

        z: 6
        hoverEnabled: true
        cursorShape: {
            const horizontal = leftEdge || rightEdge
            const vertical = topEdge || bottomEdge
            if (horizontal && vertical)
                return (leftEdge === topEdge) ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
            if (horizontal)
                return Qt.SizeHorCursor
            return Qt.SizeVerCursor
        }
        onPressed: (mouse) => {
            if (!widget.canvasItem)
                return
            widget.canvasItem.raiseWidget(widget.index)
            const origin = widget.mapToItem(widget.canvasItem, 0, 0)
            anchorLeft = origin.x
            anchorTop = origin.y
            anchorRight = origin.x + widget.width
            anchorBottom = origin.y + widget.height
        }
        onPositionChanged: (mouse) => {
            if (!pressed)
                return
            const point = mapToItem(widget.canvasItem, mouse.x, mouse.y)
            widget.resizeFrom(anchorLeft, anchorTop, anchorRight, anchorBottom,
                              leftEdge, rightEdge, topEdge, bottomEdge, point)
        }
    }

    ResizeHandle {
        x: 0
        y: titleBar.height
        width: 8
        height: widget.height - titleBar.height - 14
        leftEdge: true
    }
    ResizeHandle {
        x: widget.width - 8
        y: titleBar.height
        width: 8
        height: widget.height - titleBar.height - 14
        rightEdge: true
    }
    ResizeHandle {
        x: 14
        y: widget.height - 8
        width: widget.width - 28
        height: 8
        bottomEdge: true
    }

    Repeater {
        model: [
            { x: 0, y: 0, left: true, top: true, right: false, bottom: false },
            { x: 1, y: 0, left: false, top: true, right: true, bottom: false },
            { x: 0, y: 1, left: true, top: false, right: false, bottom: true },
            { x: 1, y: 1, left: false, top: false, right: true, bottom: true }
        ]
        delegate: Item {
            required property var modelData
            x: modelData.x === 0 ? 0 : widget.width - 16
            y: modelData.y === 0 ? 0 : widget.height - 16
            width: 16
            height: 16
            z: 7

            Rectangle {
                x: modelData.left ? 0 : 4
                y: modelData.top ? 0 : 14
                width: 12
                height: 2
                color: widget.toolMark
            }
            Rectangle {
                x: modelData.left ? 0 : 14
                y: modelData.top ? 0 : 4
                width: 2
                height: 12
                color: widget.toolMark
            }

            ResizeHandle {
                anchors.fill: parent
                leftEdge: modelData.left
                rightEdge: modelData.right
                topEdge: modelData.top
                bottomEdge: modelData.bottom
            }
        }
    }

    Component {
        id: fighterComp
        FighterModule {
            width: bodyLoader.width
            height: bodyLoader.height
            lightMode: widget.lightMode
            toolFill: widget.toolFill
            toolBorder: widget.toolBorder
            toolMark: widget.toolMark
            ink: widget.ink
        }
    }

    Component {
        id: scanComp
        ScanModule {
            width: bodyLoader.width
            height: bodyLoader.height
            lightMode: widget.lightMode
            toolFill: widget.toolFill
            toolBorder: widget.toolBorder
            toolMark: widget.toolMark
            ink: widget.ink
        }
    }

    Component {
        id: unknownComp
        Item {
            width: bodyLoader.width
            height: bodyLoader.height
            Text {
                anchors.centerIn: parent
                text: "THIS MODULE IS NOT INSTALLED"
                color: widget.ink
                font.pixelSize: 11
                font.letterSpacing: 1.1
            }
        }
    }
}
