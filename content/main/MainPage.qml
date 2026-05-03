import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import MyApp

Page {
    id: main
    property string name
    property string letter
    leftPadding: 0
    header: Header {
        loggedUserName: main.name
        letter: main.letter
    }
    background: Rectangle {
        color: "white"
    }
}
