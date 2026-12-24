import QtQuick
import Glacier.Keyboard

// A combining mark shows on a dotted circle (U+25CC) and types alone
KeyboardTestCase {
    name: "CombiningMarks"

    KeyboardsLayoutModel {
        id: layoutModel
    }

    // The labels of the accent popup, in their order
    function accentLabels(key) {
        const row = findChild(key, "accentRow")
        let labels = ""
        for (let i = 0; i < row.children.length; i++) {
            if (row.children[i].text !== undefined)
                labels += row.children[i].text
        }
        return labels
    }

    function test_markKey() {
        keyboard.keyboardLayout = layoutModel.getKeyboardByCode("th")
        wait(100)
        const maiHanAkat = characterKey("\u0E31")
        compare(maiHanAkat.label, "\u25CC\u0E31")
        tap(maiHanAkat)
        compare(typedText(), "\u0E31")
    }

    function test_markAccent() {
        keyboard.keyboardLayout = layoutModel.getKeyboardByCode("th")
        wait(100)
        const maiHanAkat = characterKey("\u0E31")
        press(0, maiHanAkat)
        tryVerify(function() { return findChild(maiHanAkat, "accentPopup").visible }, 2000, "the accents show")
        compare(accentLabels(maiHanAkat), "\u25CC\u0E31\u25CC\u0E36")
        move(0, maiHanAkat, maiHanAkat.width, -maiHanAkat.height)
        release(0, maiHanAkat, maiHanAkat.width, -maiHanAkat.height)
        compare(typedText(), "\u0E36")
    }

    // A letter shows as it is
    function test_letterKey() {
        keyboard.keyboardLayout = layoutModel.getKeyboardByCode("th")
        wait(100)
        compare(characterKey("\u0E23").label, "\u0E23")
    }
}
