import QtQuick
import Glacier.Keyboard

// The label of every key fits in the colored part of the key: the "123" and "ABC" of the symbol key, "1/2" of
// Shift, the icons, a label of the Enter key, the language name on the space bar, in every layout and orientation.
KeyboardTestCase {
    name: "Labels"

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

    TextMetrics {
        id: metrics
    }

    function cleanup() {
        releaseAll()
        MInputMethodQuick.contentType = 0
        MInputMethodQuick.actionKeyOverride.label = ""
        keyboard.layout.inSymView = false
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode("en")
        turn(0)
    }

    // The keys under item
    function keys(item, found) {
        for (let i = 0; i < item.children.length; i++) {
            const child = item.children[i]
            if (!child.visible)
                continue
            if (typeof child.text !== 'undefined' && typeof child.pressed !== 'undefined')
                found.push(child)
            else
                keys(child, found)
        }
        return found
    }

    // The painted label texts and icons of the key lie inside its first rectangle, the colored part
    function checkKey(key, misfits) {
        let background = null
        for (let i = 0; i < key.children.length && !background; i++) {
            if (key.children[i] instanceof Rectangle)
                background = key.children[i]
        }
        verify(background, "the key " + key.text + " has a background")
        const box = background.mapToItem(keyboard, 0, 0, background.width, background.height)
        checkLabels(key, box, misfits, key.text)
    }

    function checkLabels(item, box, misfits, name) {
        for (let i = 0; i < item.children.length; i++) {
            const child = item.children[i]
            if (!child.visible || child.objectName === "accentPopup")
                continue
            let width = 0
            let height = 0
            if (child instanceof Text && child.text !== "") {
                width = child.paintedWidth
                // The line is higher than the letters; a text that does not shrink must keep its letters inside
                if (child.fontSizeMode === Text.FixedSize) {
                    metrics.font = child.font
                    metrics.text = child.text
                    height = metrics.tightBoundingRect.height
                } else {
                    height = child.paintedHeight
                }
            } else if (child instanceof Image && child.status === Image.Ready) {
                width = child.paintedWidth
                height = child.paintedHeight
            } else {
                checkLabels(child, box, misfits, name)
                continue
            }
            // Both are centered in their item
            const center = child.mapToItem(keyboard, child.width / 2, child.height / 2)
            const left = center.x - width / 2
            const top = center.y - height / 2
            // Half a pixel for rounding
            if (left < box.x - 0.5 || top < box.y - 0.5 || left + width > box.x + box.width + 0.5
                    || top + height > box.y + box.height + 0.5) {
                misfits.push((child instanceof Text ? "\"" + child.text + "\"" : String(child.source)) + " "
                             + Math.round(width) + "x" + Math.round(height) + " in " + Math.round(box.width) + "x"
                             + Math.round(box.height))
            }
        }
    }

    function checkLayout(what) {
        wait(100)
        const misfits = []
        const found = keys(keyboard.layout, [])
        verify(found.length > 10 || keyboard.layout.totalCharButtons === 4, "keys found: " + found.length)
        for (let i = 0; i < found.length; i++)
            checkKey(found[i], misfits)
        compare(misfits.length, 0, what + ": " + misfits.join(", "))
    }

    function test_layouts_data() {
        const data = []
        for (let i = 0; i < layoutCodes.count; i++) {
            const code = layoutCodes.objectAt(i).code
            data.push({ tag: code + " portrait", code: code, angle: 0 })
            data.push({ tag: code + " landscape", code: code, angle: 90 })
        }
        return data
    }

    function test_layouts(data) {
        turn(data.angle)
        keyboard.keyboardLayout = layoutsModel.getKeyboardByCode(data.code)
        checkLayout("letters")
        keyboard.layout.inSymView = true
        checkLayout("symbols")
    }

    function test_enterLabel_data() {
        return [
            { tag: "portrait", angle: 0, contentType: 0 },
            { tag: "landscape", angle: 90, contentType: 0 },
            { tag: "digits", angle: 0, contentType: 1 }
        ]
    }

    // An application may name the Enter key, e.g. "Send"
    function test_enterLabel(data) {
        turn(data.angle)
        MInputMethodQuick.contentType = data.contentType
        MInputMethodQuick.actionKeyOverride.label = "Send"
        checkLayout("Enter labeled Send")
    }

    function test_digits() {
        MInputMethodQuick.contentType = 1
        checkLayout("digits")
    }
}
