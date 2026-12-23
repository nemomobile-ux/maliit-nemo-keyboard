import QtQuick

// Every touch on the keys area hits a key: the padding around and between the keys, the room beside a short row and
// the edges of the keyboard belong to the nearest key. The bottom edge of a phone screen is hard to hit.
KeyboardTestCase {
    id: touchArea

    // The area of the keys, without the suggestion bar; the parent of the layout
    property Item keysArea: keyboard.layout.parent

    name: "TouchArea"

    function cleanup() {
        releaseAll()
        MInputMethodQuick.contentType = 0
        turn(0)
    }

    // The application turns, as maliit-server reports it
    function turn(angle) {
        MInputMethodQuick.appOrientation = angle
        keyboard.setKeyboardLayout()
        keysArea = keyboard.layout.parent
        tryVerify(function() { return keyboard.height > 0 && keyboard.y === -keyboard.height }, 5000,
                  "the keyboard slides in")
        waitForRows()
    }

    // The rows place their keys in the next frame
    function waitForRows() {
        wait(100)
    }

    // A text field for numbers gets the digit keyboard
    function showDigits() {
        MInputMethodQuick.contentType = 1
        waitForRows()
        verify(keyboard.layout.totalCharButtons === 4, "the digit keyboard")
    }

    function pressAt(id, x, y) {
        let point = keysArea.mapToItem(touchArea, x, y)
        touches.press(id, touchArea, point.x, point.y).commit()
        pointsDown[id] = { "x": point.x, "y": point.y }
    }

    function releaseAt(id, x, y) {
        let point = keysArea.mapToItem(touchArea, x, y)
        touches.release(id, touchArea, point.x, point.y).commit()
        delete pointsDown[id]
    }

    // The middle of the key in the coordinates of the keys area
    function keyCenter(key) {
        return key.mapToItem(keysArea, key.width / 2, key.height / 2)
    }

    // A touch at x, y of the keys area presses the key; the release types it
    function checkTouch(x, y, key) {
        pressAt(0, x, y)
        verify(key.pressed, "the touch at " + Math.round(x) + ", " + Math.round(y) + " presses " + key.text)
        releaseAt(0, x, y)
        verify(!key.pressed, "the release lets " + key.text + " go")
    }

    // Points every 4 pixels over the whole keys area, its last row and column included, all hit a key
    function checkEveryPointHitsAKey() {
        let width = keysArea.width
        let height = keysArea.height
        let misses = []
        for (let x = 0; x < width + 4; x += 4) {
            for (let y = 0; y < height + 4; y += 4) {
                let pointX = Math.min(x, width - 1)
                let pointY = Math.min(y, height - 1)
                if (keyboard.keyAt(pointX, pointY) === null)
                    misses.push(pointX + "," + pointY)
            }
        }
        compare(misses.length, 0, "points without a key in " + width + "x" + height + ": "
                + misses.slice(0, 10).join(" "))
    }

    function checkLetters() {
        checkEveryPointHitsAKey()
        let width = keysArea.width
        let height = keysArea.height
        // Above the top row
        let q = characterKey("q")
        checkTouch(keyCenter(q).x, 0, q)
        // Beside the second row, which is shorter than the first one
        let a = characterKey("a")
        checkTouch(0, keyCenter(a).y, a)
        let l = characterKey("l")
        checkTouch(width - 1, keyCenter(l).y, l)
        // The bottom corner and the bottom edge
        let enter = functionKey(Qt.Key_Return)
        checkTouch(width - 1, height - 1, enter)
        checkTouch(keyCenter(enter).x, height - 1, enter)
        // Enter commits a line break
        compare(typedText(), "qal\n\n")
    }

    function checkDigits() {
        showDigits()
        checkEveryPointHitsAKey()
        let width = keysArea.width
        let height = keysArea.height
        let one = characterKey("1")
        checkTouch(0, 0, one)
        checkTouch(keyCenter(one).x, 0, one)
        let minus = characterKey("-")
        checkTouch(width - 1, 0, minus)
        let enter = functionKey(Qt.Key_Return)
        checkTouch(width - 1, height - 1, enter)
        checkTouch(keyCenter(enter).x, height - 1, enter)
        compare(typedText(), "11-\n\n")
    }

    function test_lettersPortrait() {
        checkLetters()
    }

    function test_lettersLandscape() {
        turn(90)
        compare(keyboard.width, MInputMethodQuick.screenHeight)
        checkLetters()
    }

    function test_digitsPortrait() {
        checkDigits()
    }

    function test_digitsLandscape() {
        turn(90)
        checkDigits()
    }

    // A finger that leaves the keyboard over the application types nothing, as before
    function test_outsideTheKeys() {
        compare(keyboard.keyAt(-1, keysArea.height / 2), null)
        compare(keyboard.keyAt(keysArea.width / 2, -1), null)
        compare(keyboard.keyAt(keysArea.width + 1, keysArea.height / 2), null)
    }
}
