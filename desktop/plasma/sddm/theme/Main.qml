import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#16131f"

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
            GradientStop { position: 0.0; color: "#800a0714" }
            GradientStop { position: 0.45; color: "#140a0714" }
            GradientStop { position: 1.0; color: "#b80a0714" }
        }
    }

    Column {
        x: root.width * 0.047
        y: root.height * 0.14
        Text { text: Qt.formatTime(root.now, "HH"); color: "#f2edfb"; font.pixelSize: root.height * 0.165; font.weight: Font.Light }
        Text { text: Qt.formatTime(root.now, "mm"); color: "#ffd98f"; font.pixelSize: root.height * 0.165; font.weight: Font.Light; topPadding: -root.height * 0.045 }
        Text { text: root.now.toLocaleDateString(Qt.locale(), Locale.LongFormat); color: "#f2edfb"; font.pixelSize: root.height * 0.024 }
    }

    component Field: TextField {
        Layout.preferredWidth: 340
        Layout.preferredHeight: 48
        leftPadding: 22
        rightPadding: 22
        color: "#f2edfb"
        placeholderTextColor: "#aba3c6"
        font.pixelSize: 16
        background: Rectangle {
            radius: 24
            color: "#d91a1626"
            border.width: parent.activeFocus ? 2 : 1
            border.color: root.failed ? "#e8697d" : parent.activeFocus ? "#efb04a" : "#33ffeccc"
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height * 0.07
        spacing: 12

        Field {
            id: user
            text: userModel.lastUser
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
            background: Rectangle { radius: 23; color: parent.down ? "#c77f12" : "#efb04a" }
            contentItem: Text {
                text: qsTr("Log in")
                color: "#16131f"
                font.pixelSize: 16
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.height * 0.05
        spacing: 12

        ComboBox {
            id: session
            width: 230
            model: sessionModel
            textRole: "name"
            currentIndex: sessionModel.lastIndex
        }
        Button { text: qsTr("Sleep"); visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Button { text: qsTr("Restart"); visible: sddm.canReboot; onClicked: sddm.reboot() }
        Button { text: qsTr("Shut down"); visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }

    Component.onCompleted: (user.text === "" ? user : password).forceActiveFocus()
}
