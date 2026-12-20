import QtQuick
import QtQuick.Window

// The keyboard on a 720x1080 portrait screen with a fake input method (MInputMethodQuick), for glacier-keyboardtest
Window {
    id: window

    // Free for test steps, to keep a value between steps
    property string saved

    width: 720
    height: 1080
    color: "white"
    visible: true

    Loader {
        id: keyboardLoader
        anchors.fill: parent
        source: "../../qml/nemo-keyboard.qml"
    }
}
