import QtQuick

// Press and hold on keys without accents
KeyboardTestCase {
    name: "FunctionKeys"

    // Backspace repeats while it is held, and stops when the finger leaves the screen. Only letters with accents have
    // a long press popup: a held Backspace must not try to open one.
    function test_holdBackspace() {
        failOnWarning(/showMeMore/)
        tap(characterKey("a"))
        tap(characterKey("b"))
        tap(characterKey("c"))
        compare(typedText(), "abc")
        var backspace = functionKey(Qt.Key_Backspace)
        press(0, backspace)
        tryCompare(MInputMethodQuick, "surroundingText", "", 2000)
        release(0, backspace)
        tap(characterKey("x"))
        wait(300)
        compare(typedText(), "x")
    }

    function test_holdShift() {
        failOnWarning(/showMeMore/)
        var shift = functionKey(Qt.Key_Shift)
        press(0, shift)
        wait(1000)
        release(0, shift)
        tap(characterKey("A"))
        compare(typedText(), "A")
    }
}
