import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    required property string loggedUserName
    required property string letter

    implicitHeight: 50 // Important for ApplicationWindow.header

    // Main header background
    Rectangle {
        anchors.fill: parent
        color: "#EBF4F6" // ← Group background color (you can change this)
    }

    RowLayout {
        anchors.fill: parent
        spacing: 10

        anchors.leftMargin: 10

        // === This is the group you wanted ===
        Rectangle {
            id: titleGroup

            // Properties for this group
            implicitHeight: 35
            implicitWidth: titleRow.implicitWidth + 24 // auto size
            radius: 8
            color: "#fafafa"
            Layout.alignment: Qt.AlignVCenter
            RowLayout {
                id: titleRow
                anchors.fill: parent
                anchors.leftMargin: 4

                // Letter circle
                Rectangle {
                    id: letter
                    width: 30
                    height: 30
                    radius: 8
                    color: "#0d9887"

                    Text {
                        anchors.centerIn: parent
                        text: root.letter
                        color: "white"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }

                // Workspace name
                Text {
                    text: `${root.loggedUserName}'s Workspace'`
                    color: "black"
                    font.pixelSize: 12
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // This pushes everything after to the right side
    }
}
