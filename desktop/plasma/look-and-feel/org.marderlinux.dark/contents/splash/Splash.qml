import QtQuick

// Without animations, so that old computers start faster
Rectangle {
    id: root
    color: "#17100c"

    property int stage: 0

    Image {
        id: marten
        anchors.centerIn: parent
        source: "images/marder.svg"
        sourceSize.width: 160
        sourceSize.height: 160
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: marten.bottom
        anchors.topMargin: 32
        width: 200
        height: 4
        radius: 2
        color: "#3a2718"
        Rectangle {
            width: parent.width * Math.min(root.stage, 6) / 6
            height: parent.height
            radius: 2
            color: "#f0982f"
        }
    }
}
