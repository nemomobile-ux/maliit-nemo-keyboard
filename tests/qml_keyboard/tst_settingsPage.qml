import QtQuick
import QtTest
import Nemo.Controls
import Glacier.Keyboard

// The keyboard page of glacier-settings loads and its switch sets the digit row
TestCase {
    id: testCase
    name: "SettingsPage"
    when: windowShown
    width: 360
    height: 720

    KeyboardsLayoutModel {
        id: layoutsModel
    }

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    function cleanup() {
        layoutsModel.digitRow = false
    }

    function findItem(item, accept) {
        if (accept(item)) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            const found = findItem(item.children[i], accept)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_digitRowSwitch() {
        const window = createTemporaryObject(windowComponent, testCase, {width: testCase.width, height: testCase.height})
        window.visible = true
        const page = window.pageStack.push(Qt.resolvedUrl("../../settings-plugin/keyboard.qml"))
        verify(page, "keyboard.qml loaded")
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        const check = findItem(page, function(item) { return item.text === "Row of digits" && item.checked !== undefined })
        verify(check, "digit row switch")
        waitForRendering(page)

        mouseClick(check)
        verify(check.checked)
        tryCompare(layoutsModel, "digitRow", true)
        mouseClick(check)
        verify(!check.checked)
        tryCompare(layoutsModel, "digitRow", false)
    }
}
