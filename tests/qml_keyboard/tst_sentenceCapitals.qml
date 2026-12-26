// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// In a text field that allows it, Shift turns on after the end of a sentence; the setting turns it off
KeyboardTestCase {
    name: "SentenceCapitals"

    function cleanup() {
        releaseAll()
        MInputMethodQuick.setAutoCapitalizationEnabled(false)
        keyboard.layoutModel.sentenceCapitals = true
    }

    function typeSentence() {
        MInputMethodQuick.setAutoCapitalizationEnabled(true)
        tap(characterKey("a"))
        tap(characterKey("."))
        tap(functionKey(Qt.Key_Space))
        // A real editor reports the new cursor after the commit, not during it as the fake: once more
        MInputMethodQuick.sendKey(Qt.Key_Left)
        MInputMethodQuick.sendKey(Qt.Key_Right)
    }

    function test_onByDefault() {
        compare(keyboard.layoutModel.sentenceCapitals, true)
        typeSentence()
        verify(keyboard.layout.isShifted)
        tap(characterKey("B"))
        compare(typedText(), "a. B")
    }

    function test_settingOff() {
        keyboard.layoutModel.sentenceCapitals = false
        typeSentence()
        verify(!keyboard.layout.isShifted)
        tap(characterKey("b"))
        compare(typedText(), "a. b")
    }
}
