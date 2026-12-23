import QtQuick

// Touches on character keys, as a finger on the phone sends them
KeyboardTestCase {
    name: "Typing"

    function test_tap() {
        tap(characterKey("h"))
        tap(characterKey("i"))
        compare(typedText(), "hi")
    }

    // The key under the finger when it leaves the screen types
    function test_pressMoveRelease() {
        var q = characterKey("q")
        var w = characterKey("w")
        press(0, q)
        compare(q.pressed, true)
        move(0, w)
        compare(q.pressed, false)
        compare(w.pressed, true)
        release(0, w)
        compare(typedText(), "w")
        compare(w.pressed, false)
    }

    // Fast typing with two fingers: a second finger types the key of the first one, which is still down
    function test_secondFinger() {
        var a = characterKey("a")
        var s = characterKey("s")
        press(0, a)
        press(1, s)
        compare(typedText(), "a")
        release(1, s)
        compare(typedText(), "as")
        release(0, a)
        compare(typedText(), "as")
        compare(a.pressed, false)
        compare(s.pressed, false)
    }

    // Shift held while a letter is pressed, Shift let go first: the letter types once when it is let go, as a capital
    function test_shiftReleasedFirst() {
        var shift = functionKey(Qt.Key_Shift)
        var a = characterKey("a")
        press(1, shift)
        press(0, a)
        release(1, shift)
        compare(typedText(), "", "letting Shift go types nothing")
        verify(keyboard.layout.isShifted, "Shift is on")
        release(0, a)
        compare(typedText(), "A")
        compare(a.pressed, false)
        tap(characterKey("b"))
        compare(typedText(), "Ab")
    }
}
