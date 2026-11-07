import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Pane {
    id: root

    required property string loggedUserName
    required property string letter
    property bool lightMode: false

    signal logoutRequested()

    readonly property color barColor: lightMode ? "#F4F6F8" : "#000000"
    readonly property color titleColor: lightMode ? "#1A1A1A" : "#D6FF3F"
    readonly property color ruleColor: lightMode ? "#1A1A1A" : "#D6FF3F"
    readonly property color lineColor: lightMode ? "#C5D0DA" : "#8EA4B8"
    readonly property color nameColor: lightMode ? "#12181E" : "#FFFFFF"
    readonly property color chipColor: lightMode ? "#FFFFFF" : "#10161C"
    readonly property color chipBorder: lightMode ? "#1A1A1A" : "#D6FF3F"
    readonly property color initialColor: lightMode ? "#1A1A1A" : "#D6FF3F"
    readonly property color logoutColor: lightMode ? "#3A4A58" : "#8EA4B8"
    readonly property color logoutHover: lightMode ? "#1A1A1A" : "#D6FF3F"

    implicitHeight: 56
    padding: 0

    readonly property string initial: {
        const source = root.letter.length > 0 ? root.letter : root.loggedUserName
        return source.length > 0 ? source.charAt(0).toUpperCase() : ""
    }

    background: Rectangle {
        color: root.barColor
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: root.lineColor
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 16
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 18
            height: 2
            color: root.ruleColor
        }

        Label {
            text: "GROUND CONTROL"
            color: root.titleColor
            font.pixelSize: 12
            font.letterSpacing: 1.6
        }

        Item {
            Layout.fillWidth: true
        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: operatorRow.implicitWidth + 28
            Layout.preferredHeight: 36
            color: root.chipColor
            border.color: root.chipBorder
            border.width: 1

            Row {
                id: operatorRow
                anchors.centerIn: parent
                spacing: 10

                Label {
                    text: root.loggedUserName
                    color: root.nameColor
                    font.pixelSize: 20
                    font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter
                }
                Label {
                    text: "|"
                    color: "#8EA4B8"
                    font.pixelSize: 20
                    anchors.verticalCenter: parent.verticalCenter
                }
                Label {
                    text: root.initial
                    color: root.initialColor
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Button {
            id: logoutButton
            flat: true
            padding: 8
            implicitWidth: 36
            implicitHeight: 36
            onClicked: root.logoutRequested()

            background: Rectangle {
                color: root.chipColor
                border.width: 1
                border.color: logoutButton.hovered ? root.logoutHover : root.lineColor
            }

            contentItem: IconGlyph {
                name: "log-out"
                onLight: root.lightMode
            }
        }
    }
}
