import QtQuick

// The keyboard follows the turns of the application: the landscape letters at 90 and 270 degrees, the portrait
// letters at 0 and 180, and the digits in number fields in every orientation.
KeyboardTestCase {
    name: "Rotation"

    function cleanup() {
        releaseAll()
        MInputMethodQuick.contentType = 0
        turn(0)
    }

    // The layout that shows now: KeyboardPortrait, KeyboardLandscape or KeyboardDigits
    function layoutType() {
        return String(keyboard.layout).split("_")[0].split("(")[0]
    }

    function test_letters_data() {
        return [
            { tag: "0", angle: 0, layout: "KeyboardPortrait" },
            { tag: "90", angle: 90, layout: "KeyboardLandscape" },
            { tag: "180", angle: 180, layout: "KeyboardPortrait" },
            { tag: "270", angle: 270, layout: "KeyboardLandscape" }
        ]
    }

    function test_letters(data) {
        turn(data.angle)
        compare(layoutType(), data.layout)
        verify(keyboard.layout.visible, "the layout shows")
        compare(keyboard.layout.width, keyboard.width, "the layout is as wide as the keyboard")
        tap(characterKey("q"))
        compare(typedText(), "q")
    }

    function test_turnBack() {
        turn(90)
        compare(layoutType(), "KeyboardLandscape")
        turn(0)
        compare(layoutType(), "KeyboardPortrait")
        verify(keyboard.layout.visible, "the portrait layout shows")
    }

    function test_digits_data() {
        return [
            { tag: "0", angle: 0 },
            { tag: "90", angle: 90 }
        ]
    }

    function test_digits(data) {
        turn(data.angle)
        MInputMethodQuick.contentType = 1
        wait(100)
        compare(layoutType(), "KeyboardDigits")
        turn(data.angle === 0 ? 90 : 0)
        compare(layoutType(), "KeyboardDigits", "a number field keeps the digits after a turn")
        MInputMethodQuick.contentType = 0
        wait(100)
        compare(layoutType(), data.angle === 0 ? "KeyboardLandscape" : "KeyboardPortrait")
    }
}
