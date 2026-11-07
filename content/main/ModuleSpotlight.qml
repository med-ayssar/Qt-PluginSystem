import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: spotlight

    property bool lightMode: false
    property color toolBorder: "#8EA4B8"
    property color toolMark: "#D6FF3F"
    property color ink: "#F4F4F4"

    readonly property color panelColor: lightMode ? "#F4F7FA" : "#10161C"
    readonly property color listColor: lightMode ? "#FFFFFF" : "#070B10"
    readonly property color muted: lightMode ? "#5C6E7E" : "#8EA4B8"
    readonly property color hoverColor: lightMode ? "#E7EEF4" : "#1A2833"
    readonly property string query: field.text
    readonly property int matchCount: {
        const typed = query
        let count = 0
        const total = moduleCatalog.moduleCount
        for (let i = 0; i < total; ++i) {
            if (matches(i, typed))
                count += 1
        }
        return count
    }

    signal chosen(string moduleId, string moduleName)

    visible: false
    enabled: visible

    function matches(index, typed) {
        const entry = moduleCatalog.moduleAt(index)
        if (!entry || !entry.id)
            return false
        const q = String(typed).trim().toLowerCase()
        if (q.length === 0)
            return true
        const name = String(entry.name).toLowerCase()
        const summary = String(entry.summary).toLowerCase()
        const id = String(entry.id).toLowerCase()
        return name.indexOf(q) >= 0 || summary.indexOf(q) >= 0 || id.indexOf(q) >= 0
    }

    function open() {
        field.text = ""
        visible = true
        Qt.callLater(() => field.forceActiveFocus())
    }

    function close() {
        visible = false
        field.focus = false
    }

    function choose(index) {
        const entry = moduleCatalog.moduleAt(index)
        if (!entry || !entry.id)
            return
        chosen(entry.id, entry.name)
        close()
    }

    function chooseFirst() {
        const total = moduleCatalog.moduleCount
        for (let i = 0; i < total; ++i) {
            if (matches(i, query)) {
                choose(i)
                return
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: spotlight.lightMode ? "#12181E99" : "#000000B8"
        MouseArea {
            anchors.fill: parent
            onClicked: spotlight.close()
        }
    }

    Rectangle {
        id: panel
        z: 2
        width: Math.min(460, parent.width - 48)
        height: panelColumn.implicitHeight + 28
        anchors.centerIn: parent
        radius: 16
        color: spotlight.panelColor
        border.color: spotlight.toolBorder
        border.width: 1

        MouseArea {
            anchors.fill: parent
            z: -1
            onPressed: (mouse) => mouse.accepted = true
        }

        Column {
            id: panelColumn
            x: 14
            y: 14
            width: panel.width - 28
            spacing: 12

            RowLayout {
                width: parent.width
                spacing: 8

                Text {
                    text: "⌕"
                    color: spotlight.toolMark
                    font.pixelSize: 20
                    Layout.alignment: Qt.AlignVCenter
                }

                TextField {
                    id: field
                    Layout.fillWidth: true
                    placeholderText: "Search modules"
                    font.pixelSize: 22
                    color: spotlight.ink
                    placeholderTextColor: spotlight.muted
                    selectByMouse: true
                    leftPadding: 2
                    rightPadding: 2
                    topPadding: 6
                    bottomPadding: 8
                    background: Item {
                        implicitHeight: 36
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: spotlight.toolBorder
                        }
                    }
                    Keys.onEscapePressed: (event) => {
                        spotlight.close()
                        event.accepted = true
                    }
                    Keys.onReturnPressed: (event) => {
                        spotlight.chooseFirst()
                        event.accepted = true
                    }
                    Keys.onEnterPressed: (event) => {
                        spotlight.chooseFirst()
                        event.accepted = true
                    }
                }
            }

            Text {
                text: "INSTALLED MODULES"
                color: spotlight.muted
                font.pixelSize: 10
                font.letterSpacing: 1.4
            }

            Rectangle {
                width: parent.width
                height: Math.max(128, Math.min(280, moduleFlick.contentHeight + 2))
                color: spotlight.listColor
                border.color: spotlight.toolBorder
                border.width: 1
                clip: true

                Flickable {
                    id: moduleFlick
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: moduleColumn.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: moduleColumn
                        width: moduleFlick.width

                        Text {
                            width: parent.width
                            height: spotlight.matchCount === 0 ? 88 : 0
                            visible: spotlight.matchCount === 0
                            text: "No modules"
                            color: spotlight.muted
                            font.pixelSize: 13
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        Repeater {
                            model: moduleCatalog.moduleCount
                            delegate: Rectangle {
                                id: row
                                required property int index
                                readonly property var entry: moduleCatalog.moduleAt(index)
                                readonly property bool shown: spotlight.matches(index, spotlight.query)
                                readonly property string title: entry && entry.name ? entry.name : ""
                                readonly property string summary: entry && entry.summary ? entry.summary : ""

                                width: moduleColumn.width
                                height: shown ? 58 : 0
                                visible: shown
                                color: rowArea.containsMouse ? spotlight.hoverColor : "transparent"

                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: 1
                                    color: spotlight.lightMode ? "#E1E8EE" : "#1A2833"
                                }

                                Row {
                                    x: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 10

                                    Rectangle {
                                        width: 28
                                        height: 28
                                        color: "transparent"
                                        border.color: spotlight.toolMark
                                        border.width: 1
                                        Text {
                                            anchors.centerIn: parent
                                            text: row.title.length > 0 ? row.title.charAt(0).toUpperCase() : ""
                                            color: spotlight.toolMark
                                            font.pixelSize: 12
                                        }
                                    }

                                    Column {
                                        width: Math.max(40, row.width - 62)
                                        spacing: 2
                                        Text {
                                            width: parent.width
                                            text: row.title
                                            color: spotlight.ink
                                            font.pixelSize: 14
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            width: parent.width
                                            text: row.summary
                                            color: spotlight.muted
                                            font.pixelSize: 11
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                MouseArea {
                                    id: rowArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: spotlight.choose(row.index)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: spotlight.visible
        onActivated: spotlight.close()
    }

    WheelHandler {
        enabled: spotlight.visible
        onWheel: (event) => {
            event.accepted = true
        }
    }
}
