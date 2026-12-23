import QtQuick

// A key under the finger looks pressed: character keys and function keys (Enter, Backspace, Shift, the symbol key)
// get a darker background while they are held, and the color comes back on the release
KeyboardTestCase {
    name: "PressedKeys"

    function cleanup() {
        releaseAll()
        MInputMethodQuick.contentType = 0
        keyboard.resetKeyboard()
    }

    // The painted rectangle of the key
    function background(key) {
        var rectangle = findItem(key, function(item) {
            return item !== key && item.color !== undefined && item.radius !== undefined
        })
        verify(rectangle, "the key has a background")
        return rectangle
    }

    function checkPressedColor(key) {
        var rectangle = background(key)
        // Kept as text, a copy that the press does not change
        var releasedColor = rectangle.color.toString()
        press(0, key)
        compare(key.pressed, true)
        var pressedColor = rectangle.color.toString()
        verify(pressedColor !== releasedColor, "the pressed key changes its color from " + releasedColor)
        verify(Qt.color(pressedColor).hslLightness < Qt.color(releasedColor).hslLightness,
               "the pressed key is darker: " + pressedColor + " after " + releasedColor)
        release(0, key)
        compare(key.pressed, false)
        compare(rectangle.color.toString(), releasedColor, "the released key gets its color back")
    }

    // The behavior to keep: the character keys had it already
    function test_characterKey() {
        checkPressedColor(characterKey("q"))
    }

    function test_enter() {
        checkPressedColor(functionKey(Qt.Key_Return))
    }

    function test_backspace() {
        checkPressedColor(functionKey(Qt.Key_Backspace))
    }

    function test_shift() {
        checkPressedColor(functionKey(Qt.Key_Shift))
    }

    function test_symbolKey() {
        var symbolKey = findItem(keyboard.layout, function(item) {
            return item.caption === "123" && item.pressed !== undefined
        })
        verify(symbolKey, "the symbol key")
        checkPressedColor(symbolKey)
    }

    // The digit keyboard of number fields
    function test_digitsEnter() {
        MInputMethodQuick.contentType = 1
        // The rows place their keys in the next frame
        wait(100)
        checkPressedColor(functionKey(Qt.Key_Return))
        checkPressedColor(functionKey(Qt.Key_Backspace))
    }
}
