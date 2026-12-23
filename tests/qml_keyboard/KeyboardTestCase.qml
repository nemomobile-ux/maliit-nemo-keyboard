import QtQuick
import QtTest

// The keyboard on a 720x1080 portrait screen with the fake input method, and helpers that touch its keys. The test
// files (tst_*.qml) are test cases of this type.
TestCase {
    id: testCase

    // KeyboardBase
    property Item keyboard
    // One touch sequence for the whole test: it knows which points are down and sends them as stationary
    property var touches
    // The ids of the points that are down, with their positions
    property var pointsDown: ({})

    // TestCase is hidden by default; the keys take touches only when visible
    visible: true
    width: 720
    height: 1080
    when: windowShown

    Loader {
        id: keyboardLoader
        anchors.fill: parent
        source: "../../qml/nemo-keyboard.qml"
    }

    function initTestCase() {
        keyboard = findItem(keyboardLoader.item, function(item) {
            return item.keyboardLayout !== undefined && item.layout !== undefined
        }, true)
        verify(keyboard, "KeyboardBase found")
    }

    function init() {
        keyboardLoader.item.collapsed = false
        tryVerify(function() { return keyboard.height > 0 && keyboard.y === -keyboard.height }, 5000,
                  "the keyboard slides in")
        keyboard.resetKeyboard()
        MInputMethodQuick.clearText()
        touches = touchEvent(testCase)
        pointsDown = {}
    }

    // A failed case may leave a finger on the screen
    function cleanup() {
        releaseAll()
    }

    // The application turns, as maliit-server reports it
    function turn(angle) {
        MInputMethodQuick.appOrientation = angle
        tryVerify(function() { return keyboard.height > 0 && keyboard.y === -keyboard.height }, 5000,
                  "the keyboard slides in")
        // The rows place their keys in the next frame
        wait(100)
    }

    function releaseAll() {
        for (var id in pointsDown) {
            touches.release(Number(id), testCase, pointsDown[id].x, pointsDown[id].y).commit()
        }
        pointsDown = {}
    }

    // The first visible item under parent (parent included) for which test(item) is true; hidden ones too with all
    function findItem(parent, test, all) {
        if (!parent.visible && !all)
            return null
        if (test(parent))
            return parent
        for (var i = 0; i < parent.children.length; i++) {
            var found = findItem(parent.children[i], test, all)
            if (found)
                return found
        }
        return null
    }

    // The visible character key that types text now
    function characterKey(text) {
        var key = findItem(keyboard.layout, function(item) {
            return item.key === Qt.Key_Multi_key && item.text === text
        })
        verify(key, "a key types " + text)
        return key
    }

    // The visible key with this Qt key code, e.g. Qt.Key_Backspace
    function functionKey(code) {
        var key = findItem(keyboard.layout, function(item) {
            return item.key === code && item.pressed !== undefined
        })
        verify(key, "a key with the code " + code)
        return key
    }

    // A point of the key in the coordinates of the test case, the center moved by dx, dy
    function keyPoint(key, dx, dy) {
        return key.mapToItem(testCase, key.width / 2 + (dx || 0), key.height / 2 + (dy || 0))
    }

    function press(id, key, dx, dy) {
        var point = keyPoint(key, dx, dy)
        touches.press(id, testCase, point.x, point.y).commit()
        pointsDown[id] = { "x": point.x, "y": point.y }
    }

    function move(id, key, dx, dy) {
        var point = keyPoint(key, dx, dy)
        touches.move(id, testCase, point.x, point.y).commit()
        pointsDown[id] = { "x": point.x, "y": point.y }
        // Qt Quick delivers a move with the next frame
        wait(50)
    }

    // The other fingers stay down: without them in the event a later release does not arrive
    function release(id, key, dx, dy) {
        var point = keyPoint(key, dx, dy)
        var sequence = touches.release(id, testCase, point.x, point.y)
        for (var other in pointsDown) {
            if (Number(other) !== id)
                sequence = sequence.stationary(Number(other))
        }
        sequence.commit()
        delete pointsDown[id]
    }

    function tap(key) {
        press(0, key)
        release(0, key)
    }

    function typedText() {
        return MInputMethodQuick.surroundingText
    }
}
