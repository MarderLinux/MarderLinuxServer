import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#17100c"

    property date now: new Date()
    property bool failed: false

    function login() {
        root.failed = false
        sddm.login(user.text, password.text, session.currentIndex)
    }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.failed = true
            password.text = ""
            password.forceActiveFocus()
        }
    }

    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#80120b07" }
            GradientStop { position: 0.45; color: "#14120b07" }
            GradientStop { position: 1.0; color: "#b8120b07" }
        }
    }

    Column {
        x: root.width * 0.047
        y: root.height * 0.14
        Text { text: Qt.formatTime(root.now, "HH"); color: "#f7ecdc"; font.pixelSize: root.height * 0.165; font.weight: Font.Light }
        Text { text: Qt.formatTime(root.now, "mm"); color: "#ffd98f"; font.pixelSize: root.height * 0.165; font.weight: Font.Light; topPadding: -root.height * 0.045 }
        Text { text: root.now.toLocaleDateString(Qt.locale(), Locale.LongFormat); color: "#f7ecdc"; font.pixelSize: root.height * 0.024 }
    }

    component Field: TextField {
        Layout.preferredWidth: 340
        Layout.preferredHeight: 48
        leftPadding: 22
        rightPadding: 22
        color: "#f7ecdc"
        placeholderTextColor: "#c4ab92"
        font.pixelSize: 16
        background: Rectangle {
            radius: 24
            color: "#d9241810"
            border.width: parent.activeFocus ? 2 : 1
            border.color: root.failed ? "#e8697d" : parent.activeFocus ? "#f0982f" : "#33ffeccc"
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height * 0.07
        spacing: 12

        Field {
            id: user
            // The only user of a new computer does not have to type the name
            text: userModel.lastUser !== "" ? userModel.lastUser
                : userModel.count === 1 ? userModel.data(userModel.index(0, 0), Qt.UserRole + 1) : ""
            placeholderText: qsTr("User")
            onAccepted: password.forceActiveFocus()
        }
        Field {
            id: password
            echoMode: TextInput.Password
            placeholderText: root.failed ? qsTr("Wrong password, try again") : qsTr("Password")
            onAccepted: root.login()
        }
        Button {
            Layout.preferredWidth: 340
            Layout.preferredHeight: 46
            onClicked: root.login()
            background: Rectangle { radius: 23; color: parent.down ? "#c77f12" : "#f0982f" }
            contentItem: Text {
                text: qsTr("Log in")
                color: "#17100c"
                font.pixelSize: 16
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    component Small: Button {
        id: small
        implicitHeight: 38
        leftPadding: 18
        rightPadding: 18
        font.pixelSize: 14
        background: Rectangle {
            radius: 19
            color: small.down ? "#5a3a1f" : small.hovered ? "#e63a2718" : "#d9241810"
            border.width: small.activeFocus ? 2 : 1
            border.color: small.activeFocus ? "#f0982f" : "#33ffeccc"
        }
        contentItem: Text {
            text: small.text
            color: "#f7ecdc"
            font: small.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    // At the top, so that the row never covers the login on small screens
    Row {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.height * 0.035
        spacing: 10

        ComboBox {
            id: session
            width: 210
            implicitHeight: 38
            leftPadding: 18
            font.pixelSize: 14
            model: sessionModel
            textRole: "name"
            currentIndex: sessionModel.lastIndex
            background: Rectangle {
                radius: 19
                color: session.hovered ? "#e63a2718" : "#d9241810"
                border.width: session.activeFocus ? 2 : 1
                border.color: session.activeFocus ? "#f0982f" : "#33ffeccc"
            }
            contentItem: Text {
                text: session.displayText
                color: "#f7ecdc"
                font: session.font
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            indicator: Text {
                x: session.width - width - 16
                anchors.verticalCenter: parent.verticalCenter
                text: "\u25be"
                color: "#f0982f"
                font.pixelSize: 14
            }
            delegate: ItemDelegate {
                id: entry
                required property int index
                required property string name
                width: session.width
                height: 38
                highlighted: session.highlightedIndex === index
                background: Rectangle { color: entry.highlighted ? "#5a3a1f" : "transparent" }
                contentItem: Text {
                    text: entry.name
                    color: "#f7ecdc"
                    font: session.font
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
            }
            popup.background: Rectangle { color: "#f2241810"; border.color: "#33ffeccc" }
        }
        Small { text: qsTr("Sleep"); visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Small { text: qsTr("Restart"); visible: sddm.canReboot; onClicked: sddm.reboot() }
        Small { text: qsTr("Shut down"); visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }

    Component.onCompleted: (user.text === "" ? user : password).forceActiveFocus()
}
