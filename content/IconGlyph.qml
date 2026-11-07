import QtQuick

Item {
    id: root

    property string name: "plus"
    property bool onLight: false

    implicitWidth: 18
    implicitHeight: 18

    Image {
        anchors.fill: parent
        source: "qrc:/images/public/icons/" + (root.onLight ? "light/" : "dark/") + root.name + ".svg"
        sourceSize.width: Math.max(1, root.width * 2)
        sourceSize.height: Math.max(1, root.height * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
