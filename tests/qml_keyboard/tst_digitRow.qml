import QtQuick
import Glacier.Keyboard

// The setting adds the digit row of the layout above the letters, in portrait and landscape
KeyboardTestCase {
    name: "DigitRow"

    KeyboardsLayoutModel {
        id: layoutsModel
    }

    function cleanup() {
        releaseAll()
        keyboard.digitRow = false
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode("en")
        turn(0)
    }

    function test_offByDefault() {
        compare(keyboard.digitRow, false)
        const one = findItem(keyboard.layout, function(item) {
            return item.key === Qt.Key_Multi_key && item.text === "1"
        })
        compare(one, null, "no digit key in the letters")
    }

    function test_typeDigits_data() {
        return [
            { tag: "portrait", angle: 0 },
            { tag: "landscape", angle: 90 }
        ]
    }

    function test_typeDigits(data) {
        turn(data.angle)
        keyboard.digitRow = true
        wait(100)
        const one = characterKey("1")
        const q = characterKey("q")
        verify(one.mapToItem(keyboard.layout, 0, 0).y < q.mapToItem(keyboard.layout, 0, 0).y, "above the letters")
        compare(one.height, q.height, "as high as the letters")
        tap(one)
        tap(characterKey("0"))
        tap(q)
        compare(typedText(), "10q")
    }

    // The keys come from the layout file, not from the keyboard
    function test_digitsOfTheLayout() {
        const layout = layoutsModel.getKeyboardByCode("en")
        layout["digits"] = ["١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩", "٠"]
        keyboard.keyboardLayout = layout
        keyboard.digitRow = true
        wait(100)
        tap(characterKey("١"))
        tap(characterKey("٠"))
        compare(typedText(), "١٠")
    }
}
