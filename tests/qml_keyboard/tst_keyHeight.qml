import QtQuick
import Glacier.Keyboard

// The colored part of a key fills most of its row, also with five or six rows (accent row, digit row), so the label
// sits inside it (to-do 478: thin bars with the letters below them on a landscape screen)
KeyboardTestCase {
    name: "KeyHeight"

    KeyboardsLayoutModel {
        id: layoutsModel
    }

    function cleanup() {
        releaseAll()
        keyboard.digitRow = false
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode("en")
        turn(0)
    }

    function test_keysFillRows_data() {
        return [
            { tag: "en portrait", code: "en", angle: 0, digitRow: false },
            { tag: "en landscape", code: "en", angle: 90, digitRow: false },
            { tag: "cs accents portrait", code: "cs_accents", angle: 0, digitRow: false },
            { tag: "cs accents landscape", code: "cs_accents", angle: 90, digitRow: false },
            { tag: "cs accents digits portrait", code: "cs_accents", angle: 0, digitRow: true },
            { tag: "cs accents digits landscape", code: "cs_accents", angle: 90, digitRow: true }
        ]
    }

    function test_keysFillRows(data) {
        turn(data.angle)
        keyboard.digitRow = data.digitRow
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode(data.code)
        wait(100)
        const keys = [characterKey("q"), characterKey("m"), functionKey(Qt.Key_Shift), functionKey(Qt.Key_Backspace)]
        for (const key of keys) {
            const background = findItem(key, function(item) { return item.objectName === "keyBackground" })
            verify(background, "the key has a background")
            verify(background.height >= key.height * 0.75,
                   "background " + background.height + " of a key " + key.height + " high")
            compare(background.y + background.height / 2, key.height / 2, "in the middle of the row")
        }
    }
}
