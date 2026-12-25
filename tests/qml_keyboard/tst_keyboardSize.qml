import QtQuick
import Glacier.Keyboard

// Every key lies inside the keys area: the rows with their padding are as high as the keyboard, in portrait,
// landscape and on the digit keyboard; the rows are not wider than the keyboard, in every layout.
KeyboardTestCase {
    name: "KeyboardSize"

    KeyboardsLayoutModel {
        id: layoutsModel
    }

    // The codes of the installed layouts
    Instantiator {
        id: layoutCodes
        model: layoutsModel
        delegate: QtObject {
            property string code: model.code
        }
    }

    function cleanup() {
        releaseAll()
        MInputMethodQuick.contentType = 0
        keyboard.layout.inSymView = false
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode("en")
        keyboard.enabledKeyboards = ["en"]
        keyboard.digitRow = false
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
            if (rect.x < -0.5 || rect.y < -0.5 || rect.x + rect.width > layout.width + 0.5
                    || rect.y + rect.height > layout.height + 0.5) {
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

    function test_layouts_data() {
        const data = []
        for (let i = 0; i < layoutCodes.count; i++) {
            const code = layoutCodes.objectAt(i).code
            for (const angle of [0, 90]) {
                const orientation = angle === 0 ? " portrait" : " landscape"
                data.push({ tag: code + orientation, code: code, angle: angle, enabled: [code] })
                data.push({ tag: code + orientation + " with the language key", code: code, angle: angle,
                            enabled: [code, "en"] })
                data.push({ tag: code + orientation + " with the digit row", code: code, angle: angle,
                            enabled: [code], digitRow: true })
            }
        }
        return data
    }

    function test_layouts(data) {
        turn(data.angle)
        keyboard.enabledKeyboards = data.enabled
        keyboard.digitRow = data.digitRow === true
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode(data.code)
        compare(keysOutside(), "", "letters: keys outside " + keyboard.layout.width + "x" + keyboard.layout.height)
        keyboard.layout.inSymView = true
        compare(keysOutside(), "", "symbols: keys outside " + keyboard.layout.width + "x" + keyboard.layout.height)
    }
}
