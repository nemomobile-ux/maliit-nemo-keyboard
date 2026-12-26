import QtQuick

// The suggestion bar completes the typed part of a word with presage. The completions come from the presage database
// /usr/share/presage/database_en.db (presage-data, which libpresage needs) and the en_US dictionary (myspell-en_US).
KeyboardTestCase {
    name: "Suggestions"

    // The words of the suggestion bar
    function suggestions() {
        const list = findItem(keyboard, function(item) {
            return item.orientation === ListView.Horizontal && item.count !== undefined && item.model !== undefined
        }, true)
        verify(list, "the suggestion bar")
        const words = []
        for (let i = 0; i < list.count; i++) {
            words.push(list.model.data(list.model.index(i, 0), Qt.UserRole + 1))
        }
        return words
    }

    function typeWord(word) {
        for (let i = 0; i < word.length; i++)
            tap(characterKey(word[i]))
        compare(typedText(), word)
    }

    // "wor" is no word: hunspell alone suggested corrections such as "war"; the completions come first.
    // The bar may still show the completions of "wo" (would world women): wait for those of "wor".
    function test_completion() {
        typeWord("wor")
        function completesWor(words) {
            return words.indexOf("world") >= 0 && words.every(function(word) { return word.startsWith("wor") })
        }
        let words = suggestions()
        for (let i = 0; i < 50 && !completesWor(words); i++) {
            wait(100)
            words = suggestions()
        }
        verify(completesWor(words), "only completions of wor, world among them: " + words.join(" "))
    }

    // A capital at the start stays
    function test_capitalCompletion() {
        tap(functionKey(Qt.Key_Shift))
        typeWord("Wor")
        tryVerify(function() { return suggestions().indexOf("World") >= 0 }, 5000, "World is suggested")
    }

    // A misspelled word without completions still gets the corrections of hunspell
    function test_correction() {
        typeWord("helo")
        tryVerify(function() { return suggestions().length > 0 }, 5000, "corrections of helo")
    }
}
