import QtQuick 2.15
import QtQuick.Layouts 2.15
import QtQuick.Controls 2.15

ColumnLayout {
    signal sucess(string name, string letter)
    signal error(string what)
    signal clear
    signal wait

    property var authIsReady

    onWait: {
        progessBarAnim.running = true;
        bar.visible = true;
        progrssBar.visible = true;
    }
    onSucess: (name, letter) => {
        progessBarAnim.running = false;
        bar.visible = false;
        authIsReady(name, letter);
    }
    onError: what => {
        progessBarAnim.running = false;
        progrssBar.visible = false;
        bar.visible = false;
        failure.visible = true;
        failureText.text = what;
    }

    onClear: {
        progessBarAnim.running = false;
        progrssBar.visible = false;
        failure.visible = false;
    }
    anchors.fill: parent
    anchors.topMargin: 35
    Rectangle {
        id: bar
        Layout.fillWidth: false
        Layout.preferredWidth: parent.width * 0.7
        Layout.preferredHeight: 15
        Layout.alignment: Qt.AlignCenter
        border.color: "#EDE9E6"
        border.width: 3
        smooth: true
        radius: 8
        visible: false

        Rectangle {
            id: progrssBar
            width: 20
            anchors.verticalCenter: parent.verticalCenter
            height: 5
            color: "#C9996B"

            SequentialAnimation {
                id: progessBarAnim
                running: false
                NumberAnimation {
                    target: progrssBar
                    property: "x"
                    from: 10
                    to: bar.width - 10 - progrssBar.width
                    easing.type: Easing.InOutQuad
                    duration: 2000
                }
                NumberAnimation {
                    target: progrssBar
                    property: "x"
                    to: 10
                    from: bar.width - progrssBar.width - 10
                    easing.type: Easing.InOutQuad
                    duration: 2000
                }
                loops: Animation.Infinite
            }
        }
    }

    ColumnLayout {
        id: failure
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
        Layout.topMargin: 20
        spacing: 2
        visible: false

        Rectangle {
            Layout.preferredWidth: 70
            Layout.preferredHeight: 70
            radius: 20
            Layout.alignment: Qt.AlignCenter
            color: "white"

            Image {
                width: 64
                height: 64
                anchors.centerIn: parent
                source: "qrc:/images/public/images/failure.svg"
                fillMode: Image.PreserveAspectFit
                sourceSize.height: 64
                sourceSize.width: 64
            }
        }
        Label {
            id: failureText
            text: "Error: User 'x' doesn't exit"
            color: "#B12C00"
            font.bold: true
            font.pixelSize: 18
            Layout.alignment: Qt.AlignBottom | Qt.AlignHCenter
        }
    }
}
