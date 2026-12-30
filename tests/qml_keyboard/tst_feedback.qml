// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import Nemo.Ngf

// A pressed key plays an ngfd event: keyboard_letter for the characters and space, keyboard_option for the other keys.
// The settings choose vibration (on by default) and sound (off).
KeyboardTestCase {
    name: "Feedback"

    function cleanup() {
        releaseAll()
        keyboard.layoutModel.keyVibration = true
        keyboard.layoutModel.keySound = false
    }

    // The events played while the keys were tapped
    function tapKeys(keys) {
        FakeNgf.played = []
        for (let i = 0; i < keys.length; i++)
            tap(keys[i])
        return FakeNgf.played
    }

    function test_defaults() {
        const played = tapKeys([characterKey("a"), functionKey(Qt.Key_Space), functionKey(Qt.Key_Backspace)])
        compare(played.length, 3)
        compare(played[0], { "event": "keyboard_letter", "media.audio": false, "media.vibra": true })
        compare(played[1].event, "keyboard_letter")
        compare(played[2], { "event": "keyboard_option", "media.audio": false, "media.vibra": true })
    }

    function test_soundOnly() {
        keyboard.layoutModel.keyVibration = false
        keyboard.layoutModel.keySound = true
        const played = tapKeys([functionKey(Qt.Key_Shift)])
        compare(played, [{ "event": "keyboard_option", "media.audio": true, "media.vibra": false }])
    }

    function test_off() {
        keyboard.layoutModel.keyVibration = false
        compare(tapKeys([characterKey("a"), functionKey(Qt.Key_Shift)]), [])
    }
}
