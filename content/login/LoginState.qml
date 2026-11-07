import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Item {
    id: root

    signal sucess(string name, string letter)
    signal error(string what)
    signal clear
    signal wait

    property var authIsReady
    property bool busy: false
    property bool failed: false

    implicitWidth: statusCol.implicitWidth
    implicitHeight: busy || failed ? statusCol.implicitHeight : 0

    onWait: {
        busy = true
        failed = false
    }
    onSucess: (name, letter) => {
        busy = false
        failed = false
        authIsReady(name, letter)
    }
    onError: what => {
        busy = false
        failed = true
        failureText.text = what
    }
    onClear: {
        busy = false
        failed = false
    }

    ColumnLayout {
        id: statusCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 8
        visible: root.busy || root.failed

        Rectangle {
            id: track
            visible: root.busy
            Layout.fillWidth: true
            Layout.preferredHeight: 2
            color: "#222222"

            Rectangle {
                id: thumb
                width: Math.max(40, track.width * 0.32)
                height: parent.height
                color: "#D6FF3F"

                SequentialAnimation {
                    running: root.busy && track.width > thumb.width
                    loops: Animation.Infinite
                    NumberAnimation {
                        target: thumb
                        property: "x"
                        from: 0
                        to: track.width - thumb.width
                        duration: 850
                        easing.type: Easing.InOutQuad
                    }
                    NumberAnimation {
                        target: thumb
                        property: "x"
                        to: 0
                        duration: 850
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }

        Label {
            visible: root.busy
            text: "Checking credentials"
            color: "#A3A3A3"
            font.pixelSize: 12
            font.letterSpacing: 0.2
            Layout.fillWidth: true
        }

        Label {
            id: failureText
            visible: root.failed
            text: "ACCESS DENIED"
            color: "#FF5C4D"
            font.pixelSize: 13
            font.letterSpacing: 0.1
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
    }
}
