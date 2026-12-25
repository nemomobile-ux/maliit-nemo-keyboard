import QtQuick
import Glacier.Keyboard

// The Czech and Slovak layouts with an accent row have a row of accented letters above the letters
KeyboardTestCase {
    name: "AccentRow"

    KeyboardsLayoutModel {
        id: layoutsModel
    }

    function cleanup() {
        releaseAll()
        keyboard.layout.inSymView = false
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode("en")
        turn(0)
    }

    function test_typeAccents_data() {
        return [
            { tag: "cs portrait", code: "cs_accents", angle: 0, first: "ě", last: "ú" },
            { tag: "cs landscape", code: "cs_accents", angle: 90, first: "ě", last: "ú" },
            { tag: "sk portrait", code: "sk_accents", angle: 0, first: "ľ", last: "ú" },
            { tag: "sk landscape", code: "sk_accents", angle: 90, first: "ľ", last: "ú" }
        ]
    }

    function test_typeAccents(data) {
        turn(data.angle)
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode(data.code)
        wait(100)
        const first = characterKey(data.first)
        const q = characterKey("q")
        verify(first.mapToItem(keyboard.layout, 0, 0).y < q.mapToItem(keyboard.layout, 0, 0).y, "above the letters")
        compare(first.height, q.height, "as high as the letters")
        tap(first)
        tap(characterKey(data.last))
        tap(q)
        compare(typedText(), data.first + data.last + "q")
    }

    // Shift gives the capitals; the symbol view keeps the accented letters
    function test_shiftAndSymbols() {
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode("cs_accents")
        wait(100)
        tap(functionKey(Qt.Key_Shift))
        tap(characterKey("Ř"))
        keyboard.layout.inSymView = true
        tap(characterKey("ř"))
        compare(typedText(), "Řř")
    }

    // The layouts without the row have four rows as before
    function test_noAccentRow() {
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode("en")
        wait(100)
        compare(findItem(keyboard.layout, function(item) {
            return item.key === Qt.Key_Multi_key && item.text === "ě"
        }), null, "no accent row")
    }
}
