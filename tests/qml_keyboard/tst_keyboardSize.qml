import QtQuick

// Every key lies inside the keys area: the rows with their padding are as high as the keyboard, in portrait,
// landscape and on the digit keyboard.
KeyboardTestCase {
    name: "KeyboardSize"

    function cleanup() {
        releaseAll()
        MInputMethodQuick.contentType = 0
        turn(0)
    }

    // The keys under item, with their rectangles in the layout
    function keyRects(item, found) {
        for (let i = 0; i < item.children.length; i++) {
            const child = item.children[i]
            if (!child.visible)
                continue
            if (typeof child.text !== 'undefined' && typeof child.pressed !== 'undefined') {
                const rect = child.mapToItem(keyboard.layout, 0, 0, child.width, child.height)
                found.push({ "name": child.text !== "" ? child.text : String(child.key), "rect": rect })
            } else {
                keyRects(child, found)
            }
        }
        return found
    }

    // The keys that stick out of the layout, which is as large as the keys area
    function keysOutside() {
        wait(100)
        const layout = keyboard.layout
        compare(layout.height, layout.parent.height, "the layout fills the keys area")
        const outside = []
        const keys = keyRects(layout, [])
        verify(keys.length > 10, "keys found: " + keys.length)
        for (let i = 0; i < keys.length; i++) {
            const rect = keys[i].rect
            // Half a pixel for rounding
            if (rect.y < -0.5 || rect.y + rect.height > layout.height + 0.5) {
                outside.push(keys[i].name + " " + Math.round(rect.x) + "," + Math.round(rect.y) + " "
                             + Math.round(rect.width) + "x" + Math.round(rect.height))
            }
        }
        return outside.join(", ")
    }

    function test_keysInside_data() {
        return [
            { tag: "letters portrait", angle: 0, contentType: 0 },
            { tag: "letters landscape", angle: 90, contentType: 0 },
            { tag: "digits portrait", angle: 0, contentType: 1 },
            { tag: "digits landscape", angle: 90, contentType: 1 }
        ]
    }

    function test_keysInside(data) {
        turn(data.angle)
        MInputMethodQuick.contentType = data.contentType
        compare(keysOutside(), "", "keys outside " + keyboard.layout.width + "x" + keyboard.layout.height)
    }
}
