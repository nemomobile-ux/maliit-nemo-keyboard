import QtQuick
import Nemo

// Press and hold on a letter shows its accents above it
KeyboardTestCase {
    name: "Accents"

    function accentPopup(key) {
        var popup = findChild(key, "accentPopup")
        verify(popup, "the key has an accent popup")
        return popup
    }

    // The letters of the popup, in their order
    function accentTexts(key) {
        var row = findChild(key, "accentRow")
        var texts = ""
        for (var i = 0; i < row.children.length; i++) {
            if (row.children[i].text !== undefined)
                texts += row.children[i].text
        }
        return texts
    }

    function holdUntilPopup(key) {
        press(0, key)
        tryVerify(function() { return accentPopup(key).visible }, 2000, "the accents show")
    }


    function test_accents() {
        var e = characterKey("e")
        holdUntilPopup(e)
        compare(accentTexts(e), "eèéêë")
        release(0, e)
    }

    // With Shift the accents are capitals, as the letter
    function test_accentsFollowShift() {
        tap(functionKey(Qt.Key_Shift))
        var e = characterKey("E")
        holdUntilPopup(e)
        compare(accentTexts(e), "EÈÉÊË")
        release(0, e)
    }

    // Each accent gets its own capital: ß has none of one letter ("SS") and stays, the cells after it keep theirs
    function test_shiftedSharpS() {
        var s = characterKey("s")
        s.accents = "sßś"
        try {
            tap(functionKey(Qt.Key_Shift))
            var capitalS = characterKey("S")
            holdUntilPopup(capitalS)
            compare(accentTexts(capitalS), "SßŚ")
            move(0, capitalS, 2 * capitalS.width, -capitalS.height)
            release(0, capitalS, 2 * capitalS.width, -capitalS.height)
            compare(typedText(), "Ś")
            tap(functionKey(Qt.Key_Shift))
            capitalS = characterKey("S")
            holdUntilPopup(capitalS)
            move(0, capitalS, capitalS.width, -capitalS.height)
            release(0, capitalS, capitalS.width, -capitalS.height)
            compare(typedText(), "Śß")
        } finally {
            s.accents = ""
        }
    }

    // The keys of another layout get the accents of that layout, not the old ones and the new ones
    function test_accentsChange() {
        var e = characterKey("e")
        e.accents = "eé"
        try {
            holdUntilPopup(e)
            compare(accentTexts(e), "eé")
            release(0, e)
        } finally {
            e.accents = "eèéêë"
        }
    }

    // A text field of another type gives the keyboard its layout again
    function test_accentsAfterContentType() {
        MInputMethodQuick.contentType = 3
        wait(100)
        MInputMethodQuick.contentType = 0
        wait(100)
        var e = characterKey("e")
        holdUntilPopup(e)
        compare(accentTexts(e), "eèéêë")
        release(0, e)
    }

    // The symbol view has no accents: the key types a digit there
    function test_noAccentsInSymbolView() {
        keyboard.layout.inSymView = true
        var three = characterKey("3")
        press(0, three)
        wait(1200)
        compare(accentPopup(three).visible, false)
        release(0, three)
        compare(typedText(), "3")
    }

    // Holding a letter and letting it go without a move types the letter, and only once
    function test_holdAndRelease() {
        var e = characterKey("e")
        holdUntilPopup(e)
        release(0, e)
        compare(typedText(), "e")
        compare(accentPopup(e).visible, false)
    }

    // The accent under the finger has the accent colour, the others the colour of a pressed key
    function test_highlightUnderFinger() {
        var e = characterKey("e")
        holdUntilPopup(e)
        var highlight = findChild(e, "accentHighlight")
        verify(Qt.colorEqual(highlight.color, Theme.accentColor), "highlight " + highlight.color)
        verify(Qt.colorEqual(accentPopup(e).color, Theme.fillDarkColor), "popup " + accentPopup(e).color)
        compare(highlight.x, 0)
        move(0, e, 2 * e.width, -e.height)
        compare(highlight.x, 2 * e.width)
        release(0, e, 2 * e.width, -e.height)
    }

    // The finger slides into the popup and chooses an accent: only the accent is typed
    function test_slideToAccent() {
        var e = characterKey("e")
        holdUntilPopup(e)
        // The third cell, above the key and two cells to the right
        move(0, e, 2 * e.width, -e.height)
        compare(e.accentIndex, 2)
        release(0, e, 2 * e.width, -e.height)
        compare(typedText(), "é")
        compare(accentPopup(e).visible, false)
    }

    // The finger may also slide along the row of keys, below the popup
    function test_slideBelowPopup() {
        var e = characterKey("e")
        holdUntilPopup(e)
        move(0, e, 3 * e.width, 0)
        release(0, e, 3 * e.width, 0)
        compare(typedText(), "ê")
    }

    // Away from the key and from the popup the finger chooses nothing: a way out without typing
    function test_slideAway() {
        var e = characterKey("e")
        holdUntilPopup(e)
        move(0, e, 0, 3 * e.height)
        compare(e.accentIndex, -1)
        release(0, e, 0, 3 * e.height)
        compare(typedText(), "")
        compare(accentPopup(e).visible, false)
        tap(characterKey("k"))
        compare(typedText(), "k")
    }

    // The popup stayed on the screen after a long press, and the next tap typed under it (to-do 269)
    function test_tapAfterAccents() {
        var e = characterKey("e")
        holdUntilPopup(e)
        release(0, e)
        tap(characterKey("k"))
        compare(typedText(), "ek")
        compare(accentPopup(e).visible, false)
    }

    // A second finger closes the popup: the held letter types its choice, then the new key types
    function test_secondFingerClosesAccents() {
        var e = characterKey("e")
        var k = characterKey("k")
        holdUntilPopup(e)
        press(1, k)
        compare(accentPopup(e).visible, false)
        compare(typedText(), "e")
        release(1, k)
        compare(typedText(), "ek")
        release(0, e)
        compare(typedText(), "ek")
    }

    // A capital accent with Shift; the Shift goes off after it as after any letter
    function test_shiftedAccent() {
        tap(functionKey(Qt.Key_Shift))
        var e = characterKey("E")
        holdUntilPopup(e)
        move(0, e, 2 * e.width, -e.height)
        release(0, e, 2 * e.width, -e.height)
        compare(typedText(), "É")
        tap(characterKey("k"))
        compare(typedText(), "Ék")
    }

    // Near the right edge the accents go to the left, so that all of them are on the screen
    function test_accentsAtTheRightEdge() {
        var o = characterKey("o")
        holdUntilPopup(o)
        var popup = accentPopup(o)
        var left = popup.mapToItem(keyboard, 0, 0).x
        verify(left >= 0 && left + popup.width <= keyboard.width, "the popup is on the keyboard: " + left)
        move(0, o, -2 * o.width, -o.height)
        release(0, o, -2 * o.width, -o.height)
        compare(typedText(), "ô")
        holdUntilPopup(o)
        release(0, o)
        compare(typedText(), "ôo")
    }
}
