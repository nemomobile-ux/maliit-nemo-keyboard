import QtQuick
import Glacier.Keyboard

// A key types its letter, which can be more than one character
KeyboardTestCase {
    name: "LetterKeys"

    KeyboardsLayoutModel {
        id: layoutModel
    }

    // The Arabic لا key types lam and alef, and its symbols in the symbol views
    function test_lamAlef() {
        keyboard.keyboardLayout = layoutModel.getKeyboardByCode("ar")
        // The keys of the new layout take their places with the next frame
        wait(100)
        const lamAlef = characterKey("لا")
        tap(lamAlef)
        compare(typedText(), "لا")
        keyboard.layout.inSymView = true
        compare(lamAlef.text, ":")
        keyboard.layout.inSymView2 = true
        compare(lamAlef.text, "&")
        keyboard.layout.inSymView2 = false
        keyboard.layout.inSymView = false
    }

    // The last key of the Finnish first row: å, then % and ‰
    function test_finnishRing() {
        keyboard.keyboardLayout = layoutModel.getKeyboardByCode("fi")
        wait(100)
        const ring = characterKey("å")
        keyboard.layout.inSymView = true
        compare(ring.text, "%")
        keyboard.layout.inSymView2 = true
        compare(ring.text, "‰")
        keyboard.layout.inSymView2 = false
        keyboard.layout.inSymView = false
    }
}
