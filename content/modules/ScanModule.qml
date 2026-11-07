import QtQuick
import QtQuick3D
import QtQuick3D.AssetUtils

Item {
    id: scan

    property bool lightMode: false
    property color toolFill: "#10161C"
    property color toolBorder: "#8EA4B8"
    property color toolMark: "#D6FF3F"
    property color ink: "#F4F4F4"

    property real yaw: 32
    property real pitch: 16
    property real distance: 1.2
    property url modelSource: "qrc:/models/3D_Dollhouse_Sink.glb"
    property string statusText: "LOADING"
    property string loadError: ""

    function fitModel() {
        const minimum = model.bounds.minimum
        const maximum = model.bounds.maximum
        const spanX = maximum.x - minimum.x
        const spanY = maximum.y - minimum.y
        const spanZ = maximum.z - minimum.z
        if (spanX <= 0 && spanY <= 0 && spanZ <= 0)
            return
        model.position = Qt.vector3d(-(minimum.x + maximum.x) / 2,
                                      -(minimum.y + maximum.y) / 2,
                                      -(minimum.z + maximum.z) / 2)
        const span = Math.max(spanX, spanY, spanZ)
        distance = Math.max(0.05, span * 1.35)
        deck.y = -spanY / 2
        const deckSpan = Math.max(spanX, spanZ) * 1.6
        deck.scale = Qt.vector3d(deckSpan, deckSpan, 1)
    }

    View3D {
        anchors.fill: parent
        camera: orbitCamera

        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Color
            clearColor: scan.lightMode ? "#D7E0E8" : "#05080C"
            antialiasingMode: SceneEnvironment.MSAA
        }

        Node {
            eulerRotation.x: scan.pitch
            eulerRotation.y: scan.yaw

            PerspectiveCamera {
                id: orbitCamera
                z: scan.distance
                clipNear: 0.001
                clipFar: 200
            }
        }

        DirectionalLight {
            eulerRotation.x: -48
            eulerRotation.y: -24
            brightness: 1.5
        }

        DirectionalLight {
            eulerRotation.x: 24
            eulerRotation.y: 150
            brightness: 0.4
        }

        Model {
            id: deck
            source: "#Rectangle"
            eulerRotation.x: -90
            materials: PrincipledMaterial {
                baseColor: scan.lightMode ? "#C5D0DA" : "#10161C"
                roughness: 0.9
            }
        }

        RuntimeLoader {
            id: model
            source: scan.modelSource
            onStatusChanged: {
                if (status === RuntimeLoader.Success) {
                    scan.statusText = "SINK"
                    scan.loadError = ""
                    scan.fitModel()
                } else if (status === RuntimeLoader.Error) {
                    scan.statusText = "MODEL FAILED"
                    scan.loadError = errorString
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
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
            scan.yaw += (mouse.x - lastX) * 0.45
            scan.pitch = Math.max(-75, Math.min(75, scan.pitch + (mouse.y - lastY) * 0.35))
            lastX = mouse.x
            lastY = mouse.y
        }
    }

    WheelHandler {
        onWheel: (event) => {
            let delta = event.angleDelta.y
            if (delta === 0)
                delta = event.pixelDelta.y
            if (delta === 0)
                return
            const factor = delta > 0 ? 0.9 : 1.12
            scan.distance = Math.max(0.02, Math.min(80, scan.distance * factor))
        }
    }

    Text {
        x: 8
        y: 6
        text: scan.statusText
        color: scan.toolMark
        font.pixelSize: 9
        font.letterSpacing: 1.3
    }

    Text {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 6
        text: "GOOGLE SCANNED OBJECTS  CC BY 4.0"
        color: scan.ink
        font.pixelSize: 8
        font.letterSpacing: 0.6
    }
}
