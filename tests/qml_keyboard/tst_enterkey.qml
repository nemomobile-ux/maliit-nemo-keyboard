import QtQuick

// The app sets the enter key through the action key override (Sailfish EnterKey.enabled)
KeyboardTestCase {
    id: enterKey

    name: "EnterKey"

    function cleanup() {
        releaseAll()
        MInputMethodQuick.actionKeyOverride.enabled = true
    }

    function test_enterActivatesActionKey() {
        tap(functionKey(Qt.Key_Return))
        compare(typedText(), "\n")
    }

    function test_disabledEnterKey() {
        MInputMethodQuick.actionKeyOverride.enabled = false
        var enter = functionKey(Qt.Key_Return)
        verify(enter.opacity < 1, "the disabled key is dimmed")
        tap(enter)
        compare(typedText(), "")

        MInputMethodQuick.actionKeyOverride.enabled = true
        tap(enter)
        compare(typedText(), "\n")
    }

    // The bottom edge of the keyboard below a disabled Enter key takes no touch either: the nearest-key search
    // gives it to Enter, not to a neighbour
    function test_disabledEnterKeyEdge() {
        MInputMethodQuick.actionKeyOverride.enabled = false
        var keysArea = keyboard.layout.parent
        var enter = functionKey(Qt.Key_Return)
        var x = enter.mapToItem(keysArea, enter.width / 2, 0).x
        var y = keysArea.height - 1
        verify(enter.mapToItem(keysArea, 0, enter.height).y <= y, "the point is below the key")
        compare(keyboard.keyAt(x, y), null)
        var point = keysArea.mapToItem(enterKey, x, y)
        touches.press(0, enterKey, point.x, point.y).commit()
        touches.release(0, enterKey, point.x, point.y).commit()
        compare(typedText(), "")
    }

    // A held Enter key activates the action once, it does not repeat: a messaging app sends the message once
    function test_heldEnterKey() {
        var enter = functionKey(Qt.Key_Return)
        press(0, enter)
        wait(1300)
        release(0, enter)
        compare(typedText(), "\n")
    }
}
