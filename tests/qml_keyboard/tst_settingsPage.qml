import QtQuick
import QtTest
import QtQuick.Controls
import Nemo.Controls
import Glacier.Keyboard

// The keyboard page of glacier-settings loads, its switches change the settings, its layouts row opens the layouts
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
        layoutsModel.setKeyboardLayoutEnabled("cs", false)
        layoutsModel.wordSuggestions = true
        layoutsModel.sentenceCapitals = true
        layoutsModel.keyVibration = true
        layoutsModel.keySound = false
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

    function openPage() {
        const window = createTemporaryObject(windowComponent, testCase, {width: testCase.width, height: testCase.height})
        window.visible = true
        const page = window.pageStack.push(Qt.resolvedUrl("../../settings-plugin/keyboard.qml"))
        verify(page, "keyboard.qml loaded")
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(page)
        return page
    }

    function switchOf(page, text) {
        const check = findItem(page, function(item) { return item.text === text && item.checked !== undefined })
        verify(check, text)
        return check
    }

    // The main page names the enabled layouts; the list of all layouts is on a page of its own
    function test_layoutsSubPage() {
        layoutsModel.setKeyboardLayoutEnabled("cs", true)
        const page = openPage()
        const row = findItem(page, function(item) { return item.label === "Layouts" })
        verify(row, "layouts row")
        compare(row.description, "English, Čeština")
        const window = page.StackView.view
        mouseClick(row)
        tryVerify(function() { return window.depth === 2 && !window.busy }, 5000)
        const czech = findItem(window.currentItem, function(item) { return item.label === "Čeština (Czech)" })
        verify(czech, "the layouts list")
        verify(czech.selected)
        mouseClick(czech)
        tryCompare(row, "description", "English")
    }

    function test_digitRowSwitch() {
        const page = openPage()
        const check = switchOf(page, "Row of digits")

        mouseClick(check)
        verify(check.checked)
        tryCompare(layoutsModel, "digitRow", true)
        mouseClick(check)
        verify(!check.checked)
        tryCompare(layoutsModel, "digitRow", false)
    }

    // The switches that are on by default
    function test_onSwitches_data() {
        return [
            { tag: "suggestions", text: "Word suggestions", setting: "wordSuggestions" },
            { tag: "capitals", text: "Capital letter at the start of a sentence", setting: "sentenceCapitals" },
            { tag: "vibration", text: "Vibration on key press", setting: "keyVibration" }
        ]
    }

    function test_onSwitches(data) {
        const check = switchOf(openPage(), data.text)
        verify(check.checked)
        mouseClick(check)
        tryCompare(layoutsModel, data.setting, false)
        mouseClick(check)
        tryCompare(layoutsModel, data.setting, true)
    }

    function test_soundSwitch() {
        const check = switchOf(openPage(), "Sound on key press")
        verify(!check.checked)
        mouseClick(check)
        tryCompare(layoutsModel, "keySound", true)
        mouseClick(check)
        tryCompare(layoutsModel, "keySound", false)
    }
}
