import QtQuick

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

    function cleanup() {
        releaseAll()
        // The popup stays open after the release: close it for the next case
        findItem(keyboard.layout, function(item) {
            if (item.accents)
                accentPopup(item).visible = false
            return false
        })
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
}
