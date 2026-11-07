import QtQuick
import QtQuick.Controls

Page {
    id: main

    property string name: "User"
    property string letter: "U"
    property real gridPhase: 0
    property bool lightMode: false

    readonly property color canvasColor: lightMode ? "#E8EEF3" : "#000000"
    readonly property color gridColor: lightMode ? "#1A2833" : "#F4F4F4"
    readonly property color toolFill: lightMode ? "#FFFFFF" : "#10161C"
    readonly property color toolBorder: lightMode ? "#1A1A1A" : "#8EA4B8"
    readonly property color toolMark: lightMode ? "#1A1A1A" : "#D6FF3F"

    signal logout()

    background: Rectangle {
        color: main.canvasColor
    }

    header: Header {
        loggedUserName: main.name
        letter: main.letter
        lightMode: main.lightMode
        onLogoutRequested: main.logout()
    }

    InfiniteCanvas {
        id: canvas
        anchors.fill: parent
        z: 0
        lightMode: main.lightMode
        gridColor: main.gridColor
        toolFill: main.toolFill
        toolBorder: main.toolBorder
        toolMark: main.toolMark
        ink: main.lightMode ? "#12181E" : "#F4F4F4"
    }

    Column {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 16
        anchors.topMargin: main.header.height + 10
        spacing: 8
        width: 36
        z: 3

        Button {
            id: settingsButton
            implicitWidth: 36
            implicitHeight: 36
            padding: 8
            flat: true
            hoverEnabled: true

            background: Rectangle {
                color: main.toolFill
                border.color: settingsButton.hovered ? main.toolMark : main.toolBorder
                border.width: 1
            }
            contentItem: IconGlyph {
                name: "settings"
                onLight: main.lightMode
            }
        }

        Button {
            id: addButton
            implicitWidth: 36
            implicitHeight: 36
            padding: 8
            flat: true
            hoverEnabled: true

            background: Rectangle {
                color: main.toolFill
                border.color: addButton.hovered ? main.toolMark : main.toolBorder
                border.width: 1
            }
            contentItem: IconGlyph {
                name: "plus"
                onLight: main.lightMode
            }
            onClicked: spotlight.open()
        }

        Button {
            id: themeButton
            implicitWidth: 36
            implicitHeight: 36
            padding: 8
            flat: true
            hoverEnabled: true
            onClicked: main.lightMode = !main.lightMode

            background: Rectangle {
                color: main.toolFill
                border.color: themeButton.hovered ? main.toolMark : main.toolBorder
                border.width: 1
            }
            contentItem: IconGlyph {
                name: main.lightMode ? "moon" : "sun"
                onLight: main.lightMode
            }
        }
    }

    ModuleSpotlight {
        id: spotlight
        anchors.fill: parent
        z: 8
        lightMode: main.lightMode
        toolBorder: main.toolBorder
        toolMark: main.toolMark
        ink: main.lightMode ? "#12181E" : "#F4F4F4"
        onChosen: (moduleId, moduleName) => canvas.place(moduleId, moduleName)
    }
}
