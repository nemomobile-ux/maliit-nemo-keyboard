/****************************************************************************************
**
** Copyright (C) 2013 Jolla Ltd.
** Contact: Pekka Vuorela <pekka.vuorela@jollamobile.com>
** Copyright (C) 2022-2023 Chupligin Sergey (NeoChapay) <neochapay@gmail.com>
** All rights reserved.
**
** This file is part of Maliit plugins
**
** You may use this file under the terms of BSD license as follows:
**
** Redistribution and use in source and binary forms, with or without
** modification, are permitted provided that the following conditions are met:
**     * Redistributions of source code must retain the above copyright
**       notice, this list of conditions and the following disclaimer.
**     * Redistributions in binary form must reproduce the above copyright
**       notice, this list of conditions and the following disclaimer in the
**       documentation and/or other materials provided with the distribution.
**     * Neither the name of the Jolla Ltd nor the
**       names of its contributors may be used to endorse or promote products
**       derived from this software without specific prior written permission.
**
** THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
** ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
** WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
** DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS OR CONTRIBUTORS BE LIABLE FOR
** ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
** (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
** LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
** ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
** (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
** SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
**
****************************************************************************************/

import QtQuick
import com.meego.maliitquick 1.0
import Glacier.Keyboard

Item {
    property Item pressedKey
    property string preedit

    Timer {
        id: autorepeatTimer

        repeat: true
        onTriggered: {
            interval = 80
            if (pressedKey !== null) {
                _handleKeyClick()
            } else {
                stop()
            }
        }
    }

    Timer{
        id: extendedKeyTimer
        repeat: false
        interval: 800
        onTriggered: {
            pressedKey.showMeMore()
        }
    }

    function _handleKeyPress(key) {
        pressedKey = key

        if (handleKeyPress())
            return

        // Only character keys have accents and showMeMore()
        if (pressedKey.accents) {
            extendedKeyTimer.start()
        }

        if (pressedKey.repeat) {
            autorepeatTimer.interval = 800
            autorepeatTimer.start()
        }
    }

    // key: the released key; a key pressed after it keeps its timers
    function _handleKeyRelease(key) {
        if (key !== undefined && key !== pressedKey)
            return
        pressedKey = null
        if (handleKeyRelease())
            return

        autorepeatTimer.stop()
        extendedKeyTimer.stop()
    }

    // key: the clicked key; the autorepeat clicks the pressed key
    function _handleKeyClick(key) {
        if (key === undefined)
            key = pressedKey

        if (handleKeyClick())
            return

        var resetShift = !keyboard.layout.isShiftLocked

        if (key.key === Qt.Key_Shift) {
            resetShift = false
        }

        // A held letter types the accent chosen in its popup, or nothing
        var text = key.accentsOpen ? key.accentText : key.text

        if ((key.key === Qt.Key_Multi_key) && (text.length)) {
            // A letter continues the word, a digit or a punctuation mark ends it. The word changes before the commit:
            // the editor may report its new text during the commit.
            if (text.toLowerCase() !== text.toUpperCase()) {
                preedit += text
            } else {
                preedit = ""
            }
            MInputMethodQuick.sendCommit(text)
        } else if (key.key === Qt.Key_Space) {
            preedit = ""
            MInputMethodQuick.sendCommit(" ")
        } else if (key.key === Qt.Key_Return) {
            preedit = ""
            MInputMethodQuick.activateActionKey()
        } else if (key.key === Qt.Key_Backspace) {
            if (MInputMethodQuick.surroundingTextValid && MInputMethodQuick.cursorPosition == 0) {
                resetShift = false
            }

            preedit = preedit.substring(0, preedit.length - 1)
            MInputMethodQuick.sendKey(Qt.Key_Backspace, 0, "\b", Maliit.KeyClick)
        } else  {
            resetShift = false
        }

        if (resetShift)
            keyboard.layout.isShifted = false
    }

    function _reset() {
        autorepeatTimer.stop()
        extendedKeyTimer.stop()
        preedit = ""
        reset()
    }

    // Takes the word from the text before the cursor, when the editor tells it. So the word follows cursor moves,
    // a tapped suggestion and accents too.
    function _updatePreedit() {
        if (!MInputMethodQuick.surroundingTextValid)
            return

        var text = MInputMethodQuick.surroundingText.substring(0, MInputMethodQuick.cursorPosition)
        var start = text.length
        while (start > 0 && text[start - 1].toLowerCase() !== text[start - 1].toUpperCase()) {
            start--
        }
        preedit = text.substring(start)
    }


    // called when button gets down. can be reimplemented to handle input. return true input is consumed
    function handleKeyPress() {
        return false
    }

    // called when button click was fully done or on autorepeat. can be reimplemented to handle input.
    // return true input was consumed.
    function handleKeyClick() {
        return false
    }

    // called when button got up either by moving out of the button or after click was done.
    // can be reimplemented. return true if input was consumed.
    function handleKeyRelease() {
        return false
    }

    // called when input state needs to be reset
    function reset() {
    }
}
