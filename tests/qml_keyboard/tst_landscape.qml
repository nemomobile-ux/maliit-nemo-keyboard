import QtQuick

// Typing in a landscape application: a turn while a key is held, the accents and the suggestion bar
KeyboardTestCase {
    name: "Landscape"

    function cleanup() {
        releaseAll()
        turn(0)
    }

    function accentPopup(key) {
        const popup = findChild(key, "accentPopup")
        verify(popup, "the key has an accent popup")
        return popup
    }

    // A turn while a finger holds a key cancels the touch: the release types nothing, the popup closes
    function test_turnWhileHeld() {
        const e = characterKey("e")
        press(0, e)
        tryVerify(function() { return accentPopup(e).visible }, 2000, "the accents show")
        turn(90)
        compare(accentPopup(e).visible, false, "the popup closed")
        releaseAll()
        compare(typedText(), "")
        tap(characterKey("q"))
        compare(typedText(), "q")
    }

    // The accent popup of the landscape keyboard: slide to the third cell, release types it
    function test_accents() {
        turn(90)
        const e = characterKey("e")
        press(0, e)
        tryVerify(function() { return accentPopup(e).visible }, 2000, "the accents show")
        move(0, e, 2 * e.width, -e.height)
        compare(e.accentIndex, 2)
        release(0, e, 2 * e.width, -e.height)
        compare(typedText(), "é")
        compare(accentPopup(e).visible, false)
    }

    // A tap on a suggestion of the turned keyboard replaces the typed word
    function test_suggestionTap() {
        turn(90)
        const word = "helo"
        for (let i = 0; i < word.length; i++)
            tap(characterKey(word[i]))
        const list = findItem(keyboard, function(item) {
            return item.orientation === ListView.Horizontal && item.count !== undefined && item.model !== undefined
        }, true)
        verify(list, "the suggestion bar")
        tryVerify(function() { return list.count > 0 && list.visible }, 5000, "suggestions of helo")
        const suggestion = list.model.data(list.model.index(0, 0), Qt.UserRole + 1)
        const delegate = list.itemAtIndex(0)
        verify(delegate, "the first suggestion")
        tap(delegate)
        compare(typedText(), suggestion + " ")
    }
}
