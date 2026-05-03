import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import MyApp

ApplicationWindow {
    id: window
    visible: true
    title: "My Application"
    leftPadding: 0
    color: "white"
    minimumWidth: 800
    minimumHeight: 400
    visibility: Window.FullScreen

    // Background for whole window
    Rectangle {
        anchors.fill: parent
        color: "white"
    }

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: loginPage
        pushExit: Transition {
            // This animates the OLD page (Login)
            SequentialAnimation {
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        to: 0.0
                        duration: 1000
                        easing.type: Easing.InOutBack
                    }
                    NumberAnimation {
                        property: "opacity"
                        to: 0.0
                        duration: 1000
                    }
                }
            }
        }

        pushEnter: Transition {
            // This animates the NEW page (Main)
            SequentialAnimation {
                PropertyAction {
                    property: "opacity"
                    value: 0
                }
                PauseAnimation {
                    duration: 1000
                } // Wait for Login to shrink
                NumberAnimation {
                    property: "opacity"
                    to: 1.0
                    duration: 800
                }
            }
        }
    }

    Connections {
        target: loginPage
    }

    // Login Page
    Component {
        id: loginPage
        Login {
            authIsReady: function (name, letter) {
                stackView.push(mainPage, {
                    name: name,
                    letter: letter
                });
            }
        }
    }

    // Main Page Component
    Component {
        id: mainPage
        MainPage {}
    }
}
