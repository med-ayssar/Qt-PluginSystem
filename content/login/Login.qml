import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Page {
    id: page
    property var authIsReady

    background: Rectangle {
        anchors.fill: parent
        color: "#F8F9FA" // Base background color

        Canvas {
            id: gridBackground
            anchors.fill: parent

            // Grid Settings
            property color dotColor: "#D0D0D0"
            property int dotSpacing: 30
            property int dotSize: 3

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = dotColor;

                for (var x = dotSpacing / 2; x < width; x += dotSpacing) {
                    for (var y = dotSpacing / 2; y < height; y += dotSpacing) {
                        ctx.beginPath();
                        ctx.arc(x, y, dotSize / 2, 0, 2 * Math.PI);
                        ctx.fill();
                    }
                }
            }

            // Redraw on resize
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
        }
    }

    Rectangle {
        id: card
        width: Math.max(300, Math.min(parent.width / 3, 500))
        height: Math.min(mainLayout.implicitHeight + 200, parent.height - 100)
        anchors.centerIn: parent
        radius: 12
        border.width: 1
        border.color: "#D0D0D0" // Matches the dot color for a cohesive look

        // Semi-transparent white (90% opacity)
        // This allows the grid dots to peek through subtly
        color: "#E6FFFFFF"

        // If you want a slight "lift" effect without extra imports:
        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: 12
            color: "transparent"
            border.width: 1
            border.color: "#20000000" // Subtle outer edge shadow
            z: -1
        }
        ScrollView {
            anchors.fill: parent
            // Ensure the ScrollView only scrolls if the card is smaller than the layout
            contentHeight: mainLayout.implicitHeight + 200
            contentWidth: parent.width
            ScrollBar.vertical.policy: ScrollBar.AsNeeded
            ColumnLayout {
                id: mainLayout // Give this an ID so the card can see its height
                anchors.fill: parent
                anchors.margins: 40
                spacing: 1 // Controls the gap between the Header, Email, and Password blocks

                // --- HEADER SECTION ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Layout.alignment: Qt.AlignHCenter

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 90
                        height: 90
                        radius: 45
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: "qrc:/images/public/images/gundam.png"
                            fillMode: Image.PreserveAspectCrop
                        }
                    }

                    Label {
                        text: "PluginSystem-Login"
                        font.bold: true
                        font.pixelSize: 22
                        color: "black"
                        Layout.alignment: Qt.AlignHCenter
                    }
                }

                // --- EMAIL SECTION ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Layout.alignment: Qt.AlignHCenter
                    Label {
                        id: emailLabel
                        text: "E-mail Address"
                        font.bold: true
                        font.pixelSize: 16
                        color: "black"
                    }

                    TextField {
                        id: emailInput
                        Layout.fillWidth: false
                        Layout.preferredWidth: card.width * 0.7
                        Layout.preferredHeight: emailLabel.implicitHeight * 1.5
                        placeholderText: "Enter your email"
                        placeholderTextColor: "#C5C7BC"
                        leftPadding: 10
                        font.bold: true

                        background: Rectangle {
                            color: "transparent"
                            radius: 8
                            border.color: emailInput.activeFocus ? "#ADD8E6" : "#C5C7BC"
                            border.width: emailInput.activeFocus ? 3 : 1
                            Behavior on border.color {

                                ColorAnimation {
                                    duration: 150
                                }
                            }
                        }
                        onTextChanged: {
                            color = "#1B211A";
                        }
                    }
                }

                // --- PASSWORD SECTION ---
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Layout.alignment: Qt.AlignHCenter
                    Label {
                        id: passwordLabel
                        text: "Password"
                        font.bold: true
                        font.pixelSize: 16
                        color: "black"
                    }

                    TextField {
                        id: passwordInput
                        Layout.fillWidth: false
                        Layout.preferredWidth: card.width * 0.7
                        Layout.preferredHeight: passwordLabel.implicitHeight * 1.5
                        placeholderText: "Enter your Password"
                        echoMode: TextInput.Password
                        placeholderTextColor: "#C5C7BC"
                        font.bold: true
                        leftPadding: 10

                        onTextChanged: {
                            color = "#1B211A";
                        }
                        passwordCharacter: "●"
                        background: Rectangle {
                            color: "transparent"
                            radius: 8
                            border.color: passwordInput.activeFocus ? "#ADD8E6" : "#C5C7BC"
                            border.width: passwordInput.activeFocus ? 3 : 1
                            Behavior on border.color {

                                ColorAnimation {
                                    duration: 150
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillHeight: false
                    Layout.preferredHeight: 100
                    Layout.fillWidth: true
                    Button {
                        id: login
                        text: "Login"
                        width: card.width * 0.7
                        height: 45
                        anchors.horizontalCenter: parent.horizontalCenter

                        onClicked: {
                            loginState.clear();
                            loginState.wait();
                            loginManager.verify(emailInput.text, passwordInput.text);
                        }
                        Connections {
                            target: loginManager
                            function onReady(map) {
                                let found = map.found;
                                if (!found) {
                                    loginState.error(map.what);
                                    return;
                                }
                                let name = map.name;
                                let letter = map.letter;
                                console.log(name, letter);
                                loginState.sucess(name, letter);
                            }
                        }
                        contentItem: Text {
                            text: parent.text
                            font.bold: true
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            transform: Translate {
                                y: login.pressed ? 2 : 0
                            }
                        }
                        background: Rectangle {
                            id: bgRect
                            color: login.pressed ? "#AACDDC" : "#81A6C6"
                            radius: 8
                            transform: Translate {
                                y: login.pressed ? 2 : 0
                            }
                        }
                        Rectangle {
                            anchors.fill: parent
                            z: -1
                            color: "#234C6A"
                            radius: 8
                            // The shadow stays put, while the button moves down over it
                            anchors.bottomMargin: login.pressed ? 0 : -3
                        }
                    }
                    LoginState {
                        id: loginState
                        authIsReady: page.authIsReady
                    }
                }
            }
        }
    }
}
