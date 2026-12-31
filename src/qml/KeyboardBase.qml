/*
 * This file is part of Maliit nemo keyboard
 *
 * Copyright (C) 2017 Eetu Kahelin
 * Copyright (C) 2012-2013 Jolla Ltd.
 * Copyright (C) 2012 John Brooks <john.brooks@dereferenced.net>
 * Copyright (C) Jakub Pavelek <jpavelek@live.com>
 * Copyright (C) 2021-2025 Chupligin Sergey <neochapay@gmail.com>
 *
 * Redistribution and use in source and binary forms, with or without modification,
 * are permitted provided that the following conditions are met:
 *
 * Redistributions of source code must retain the above copyright notice, this list
 * of conditions and the following disclaimer.
 * Redistributions in binary form must reproduce the above copyright notice, this list
 * of conditions and the following disclaimer in the documentation and/or other materials
 * provided with the distribution.
 * Neither the name of Nokia Corporation nor the names of its contributors may be
 * used to endorse or promote products derived from this software without specific
 * prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY
 * EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
 * MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL
 * THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 * EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
 * HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
 * OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
 * SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 *
 */

import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

import Nemo.Ngf

import com.meego.maliitquick 1.0

import Glacier.Keyboard

import "touchpointarray.js" as ActivePoints

Item {
    id: keyboard

    KeyboardsLayoutModel{
        id: keyboardModel
    }
    // The keys take their labels from it
    readonly property alias layoutModel: keyboardModel

    Connections{
        target: MInputMethodQuick
        function onContentTypeChanged() {
            keyboardModel.contentType = MInputMethodQuick.contentType
            keyboard.keyboardLayout = keyboardModel.getKeyboardByCode(lastKeyboardLayout)
        }
    }

    property Item layout
    property bool portraitMode
    // The suggestion bar takes room above the keys only where words are suggested: not in number, phone number, email
    // address and web address fields (Maliit content types 1-4), not with prediction off, not with the setting off.
    // Dictionary words don't help in an address, and a tapped suggestion would add a space.
    readonly property bool suggestionBar: keyboardModel.wordSuggestions && MInputMethodQuick.predictionEnabled
                                          && (MInputMethodQuick.contentType < 1 || MInputMethodQuick.contentType > 4)

    signal swipedDown()

    //property Item pressedKey
    property Item lastPressedKey
    property Item lastInitialKey

    property string deadKeyAccent
    property bool shiftKeyPressed
    // counts how many character keys have been pressed since the ActivePoints array was empty
    property int characterKeyCounter
    property bool closeSwipeActive
    property int closeSwipeThreshold: height*.3

    property variant keyboardLayout: keyboardModel.getKeyboardByCode(lastKeyboardLayout)
    property variant enabledKeyboards: keyboardModel.enabledKeyboards
    property alias lastKeyboardLayout: keyboardModel.lastKeyboardLayout
    // The setting: a row of the digits above the letters
    property bool digitRow: keyboardModel.digitRow
    // Not above a row of accented letters (cs, sk): six rows would be too low
    readonly property bool digitRowShown: digitRow && !(keyboardLayout && keyboardLayout["row0"])
    // The key beside the space bar types the at sign in email address fields and the slash in web address fields
    // (Maliit.EmailContentType 3, UrlContentType 4), as in Sailfish OS; the dot is on the other side
    readonly property string commaKeyCaption: MInputMethodQuick.contentType === 3 ? "@"
                                            : MInputMethodQuick.contentType === 4 ? "/" : ","

    height: layout ? keysArea.height + spellChecker.height : 0
    onPortraitModeChanged: cancelAllTouchPoints()
    onLayoutChanged: if (layout) layout.parent = keysArea
    // if height changed while touch point was being held
    // we can't rely on point values anymore
    onHeightChanged: closeSwipeActive = false

    InputHandler {
        id: inputHandler
        // No suggestions without the bar, e.g. in a password field without prediction
        onPreeditChanged: spellchecker.check(keyboard.suggestionBar ? preedit : "")
    }

    // ngfd plays the events of ngfd-settings-nemo; the media flags let only the chosen kinds of feedback through
    NonGraphicalFeedback {
        id: letterFeedback
        event: "keyboard_letter"
        properties: [
            NgfProperty { name: "media.audio"; value: keyboardModel.keySound },
            NgfProperty { name: "media.vibra"; value: keyboardModel.keyVibration }
        ]
    }

    NonGraphicalFeedback {
        id: optionFeedback
        event: "keyboard_option"
        properties: [
            NgfProperty { name: "media.audio"; value: keyboardModel.keySound },
            NgfProperty { name: "media.vibra"; value: keyboardModel.keyVibration }
        ]
    }

    Popper {
        id: popper
        z: 10
        target: lastPressedKey
    }

    Timer {
        id: pressTimer
        interval: 500
    }

    SpellChecker{
        id: spellchecker
        width: parent.width
        height: keyboard.suggestionBar ? parent.height/5 : 0
        limit: 3
        language: keyboardLayout["code"]
        onPredictionApplied: inputHandler.preedit = ""
    }

    Rectangle{
        id: keyboardBack
        anchors.fill: keysArea
        color: Theme.backgroundColor
    }

    Item{
        id: keysArea
        width: parent.width
        height: keyboard.suggestionBar ? parent.height/5*4 : parent.height

        anchors.top: spellchecker.bottom

        Rectangle {
            id: tracker
            width: Theme.itemWidthExtraSmall/2
            height: width
            radius: width
            border.width: width/12
            x:keysArea.width/2-tracker.width/2
            y:keysArea.height/2-tracker.height/2
            z: 100
            color: Theme.accentColor
            Drag.active: mouseArea.drag.active
            visible: MInputMethodQuick.contentType != 1 && MInputMethodQuick.contentType != 2
            Timer {
                id: movetimer
                interval: 200
                repeat: true
                property int key
                onTriggered: {
                    MInputMethodQuick.sendKey(key)
                }
            }

            MouseArea {
                id:mouseArea
                width: parent.width*1.5
                height: width
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                property int _startlX: keysArea.width/2 - parent.width/2
                property int _startlY: keysArea.height/2 - parent.width/2
                property bool moved
                drag.target: tracker
                drag.axis: Drag.XAndYAxis
                drag {
                    maximumX: _startlX+tracker.width
                    minimumX: _startlX-tracker.width
                    minimumY: _startlY-tracker.width
                    maximumY: _startlY+tracker.width
                }
                drag.onActiveChanged: {
                    if(!drag.active)
                    {
                        movetimer.stop()
                        movetimer.key = -1
                    }
                }
                onPositionChanged: {
                    moved=true
                    if(Math.abs(tracker.x - mouseArea._startlX)>=Math.abs(tracker.y - mouseArea._startlY)){
                        if (tracker.x < mouseArea._startlX) {
                            movetimer.key = Qt.Key_Left
                            movetimer.start()
                        }else if (tracker.x > mouseArea._startlX) {
                            movetimer.key = Qt.Key_Right
                            movetimer.start()
                        }
                    }else if (tracker.y < mouseArea._startlY) {
                        movetimer.key = Qt.Key_Up
                        movetimer.start()
                    }else if (tracker.y > mouseArea._startlY) {
                        movetimer.key = Qt.Key_Down
                        movetimer.start()
                    }
                }
                onReleased: {
                    if(!moved) {
                        keyboard.handlePressed(keyboard.createPointArray((tracker.x + mouse.x), tracker.y + mouse.y))
                        keyboard.handleReleased(keyboard.createPointArray((tracker.x + mouse.x), tracker.y + mouse.y))
                    }
                    moved=false
                }

                states: [
                    State {
                        name: "default"
                        when: !mouseArea.drag.active
                    }
                ]

                transitions: [
                    Transition {
                        to: "default"
                        NumberAnimation {
                            target: tracker
                            properties: "x"
                            to: mouseArea._startlX
                            duration: 100
                        }
                        NumberAnimation {
                            target: tracker
                            properties: "y"
                            to: mouseArea._startlY
                            duration: 100
                        }
                    }
                ]
            }
        }
        MouseArea {
            enabled: false
            anchors.fill: parent

            onPressed: function(mouse) { keyboard.handlePressed(keyboard.createPointArray(mouse.x, mouse.y)) }
            onPositionChanged: function(mouse) { keyboard.handleUpdated(keyboard.createPointArray(mouse.x, mouse.y)) }
            onReleased: function(mouse) { keyboard.handleReleased(keyboard.createPointArray(mouse.x, mouse.y)) }
            onCanceled: keyboard.cancelAllTouchPoints()
        }

        MultiPointTouchArea {
            anchors.fill: parent

            onPressed: function(touchPoints) { keyboard.handlePressed(touchPoints) }
            onUpdated: function(touchPoints) { keyboard.handleUpdated(touchPoints) }
            onReleased: function(touchPoints) { keyboard.handleReleased(touchPoints) }
            onCanceled: function(touchPoints) { keyboard.handleCanceled(touchPoints) }
        }
    }

    Connections {
        target: MInputMethodQuick
        function onCursorPositionChanged() {
            applyAutocaps()
            inputHandler._updatePreedit()
        }

        function onInputMethodReset() {
            inputHandler._reset()
        }
    }

    function createPointArray(pointX, pointY) {
        var pointArray = new Array
        pointArray.push({"pointId": 1, "x": pointX, "y": pointY,
                            "startX": pointX, "startY": pointY })
        return pointArray
    }

    function handlePressed(touchPoints) {
        closeSwipeActive = true
        pressTimer.start()
        for (var i = 0; i < touchPoints.length; i++) {
            var point = ActivePoints.addPoint(touchPoints[i])
            updatePressedKey(point)
        }
    }

    function handleUpdated(touchPoints) {
        for (var i = 0; i < touchPoints.length; i++) {
            var incomingPoint = touchPoints[i]
            var point = ActivePoints.findById(incomingPoint.pointId)
            if (point === null)
                continue

            point.x = incomingPoint.x
            point.y = incomingPoint.y

            if (ActivePoints.array.length === 1
                    && closeSwipeActive
                    && pressTimer.running
                    && (point.y - point.startY > closeSwipeThreshold)) {
                swipedDown()
                if (point.pressedKey) {
                    inputHandler._handleKeyRelease(point.pressedKey)
                    point.pressedKey.pressed = false
                }
                lastPressedKey = null
                pressTimer.stop()
                ActivePoints.remove(point)
                return
            }

            // While the accents show, the finger stays on its key and chooses an accent
            if (point.pressedKey && point.pressedKey.accentsOpen) {
                var keyPoint = keysArea.mapToItem(point.pressedKey, point.x, point.y)
                point.pressedKey.selectAccent(keyPoint.x, keyPoint.y)
                continue
            }

            updatePressedKey(point)
        }
    }

    function triggerKey(pressedKey) {

        if (pressedKey === null)
            return

        inputHandler._handleKeyClick(pressedKey)

        pressedKey.clicked()
        inputHandler._handleKeyRelease(pressedKey)

        pressedKey.pressed = false
        pressedKey = null
    }

    function handleReleased(touchPoints) {

        for (var i = 0; i < touchPoints.length; i++) {
            var point = ActivePoints.findById(touchPoints[i].pointId)
            if (point === null)
                continue

            if (point.pressedKey === null) {
                ActivePoints.remove(point)
                continue
            }


            triggerKey(point.pressedKey)


            if (point.pressedKey.key !== Qt.Key_Shift) {
                deadKeyAccent = ""
            }
            if (point.pressedKey === lastPressedKey) {
                lastPressedKey = null
            }

            ActivePoints.remove(point)
        }

        if (ActivePoints.array.length === 0) {
            characterKeyCounter = 0
        }
    }

    function isPressed(keyType) {
        return ActivePoints.findByKeyType(keyType) !== null
    }

    function handleCanceled(touchPoints) {
        for (var i = 0; i < touchPoints.length; i++) {
            cancelTouchPoint(touchPoints[i].pointId)
        }
    }

    function cancelTouchPoint(pointId) {
        var point = ActivePoints.findById(pointId)
        if (!point)
            return

        if (point.pressedKey) {
            inputHandler._handleKeyRelease(point.pressedKey)
            point.pressedKey.pressed = false
            if (lastPressedKey === point.pressedKey) {
                lastPressedKey = null
            }
        }
        if (lastInitialKey === point.initialKey) {
            lastInitialKey = null
        }

        ActivePoints.remove(point)
    }

    function cancelAllTouchPoints() {
        while (ActivePoints.array.length > 0) {
            cancelTouchPoint(ActivePoints.array[0].pointId)
        }
    }

    function updatePressedKey(point) {
        var key = keyAt(point.x, point.y)
        if (point.pressedKey === key)
            return

        if (point.pressedKey !== null) {
            inputHandler._handleKeyRelease(point.pressedKey)
            point.pressedKey.pressed = false
        }

        point.pressedKey = key
        if (!point.initialKey) {
            point.initialKey = point.pressedKey
            lastInitialKey = point.initialKey
        }

        lastPressedKey = point.pressedKey

        if (point.pressedKey !== null) {
            // when typing fast with two finger, one finger might be still pressed when the other hits screen.
            // on that case, trigger input from previous character
            releasePreviousCharacterKey(point)
            point.pressedKey.pressed = true
            inputHandler._handleKeyPress(point.pressedKey)
            playFeedback(point.pressedKey)
        }
    }

    function playFeedback(key) {
        if (!keyboardModel.keySound && !keyboardModel.keyVibration)
            return
        if (key.key === Qt.Key_Multi_key || key.key === Qt.Key_Space)
            letterFeedback.play()
        else
            optionFeedback.play()
    }

    function existingCharacterKey(ignoredPoint) {
        for (var i = 0; i < ActivePoints.array.length; i++) {
            var point = ActivePoints.array[i]
            if (point !== ignoredPoint
                    && point.pressedKey
                    && point.pressedKey.key === Qt.Key_Multi_key) {
                return point
            }
        }
    }

    function releasePreviousCharacterKey(ignoredPoint) {
        var existing = existingCharacterKey(ignoredPoint)
        if (existing) {
            triggerKey(existing.pressedKey)
            ActivePoints.remove(existing)
        }
    }

    // x, y in the coordinates of keysArea. Every touch on the keys area hits a key: one in the padding around and
    // between the keys, beside a short row or at the edge of the keyboard takes the nearest key.
    function keyAt(x, y) {
        if (layout === null)
            return null

        var item = layout
        let itemX = x - layout.x
        let itemY = y - layout.y

        while ((item = item.childAt(itemX, itemY)) != null) {
            if (typeof item.text !== 'undefined' && typeof item.pressed !== 'undefined') {
                return item.enabled ? item : null
            }

            // Cheaper mapToItem, assuming we're not using anything fancy.
            itemX -= item.x
            itemY -= item.y
        }

        // A finger that slides off the keyboard chooses nothing
        if (x < 0 || y < 0 || x > keysArea.width || y > keysArea.height)
            return null

        // The nearest row first, then the nearest key in it: beside a short row the finger hits a key of that row
        const keys = []
        addVisibleKeys(layout, layout.x, layout.y, keys)
        let nearestKey = null
        let nearestDx = 0
        let nearestDy = 0
        for (let i = 0; i < keys.length; i++) {
            // The distances from the point to the rectangle of the key
            const key = keys[i]
            const dx = Math.max(key.x - x, 0, x - (key.x + key.item.width))
            const dy = Math.max(key.y - y, 0, y - (key.y + key.item.height))
            if (nearestKey === null || dy < nearestDy || (dy === nearestDy && dx < nearestDx)) {
                nearestKey = key.item
                nearestDx = dx
                nearestDy = dy
            }
        }
        // The edge next to a disabled key does nothing, as the key itself
        return nearestKey !== null && nearestKey.enabled ? nearestKey : null
    }

    // Adds the visible keys under item to keys, with their position in keysArea; item is at x, y
    function addVisibleKeys(item, x, y, keys) {
        for (let i = 0; i < item.children.length; i++) {
            const child = item.children[i]
            if (!child.visible)
                continue

            if (typeof child.text !== 'undefined' && typeof child.pressed !== 'undefined') {
                if (child.width > 0 && child.height > 0)
                    keys.push({ "item": child, "x": x + child.x, "y": y + child.y })
            } else {
                addVisibleKeys(child, x + child.x, y + child.y, keys)
            }
        }
    }

    function resetKeyboard() {
        if (!layout)
            return
        cancelAllTouchPoints()
        layout.isShifted = false
        layout.isShiftLocked = false
        layout.inSymView = false
        layout.inSymView2 = false
        inputHandler._reset()
        lastPressedKey = null
        lastInitialKey = null
        deadKeyAccent = ""
    }

    function applyAutocaps() {
        if (MInputMethodQuick.surroundingTextValid
                && MInputMethodQuick.contentType === Maliit.FreeTextContentType
                && MInputMethodQuick.autoCapitalizationEnabled
                && keyboardModel.sentenceCapitals
                && !MInputMethodQuick.hiddenText
                && layout && layout.isShiftLocked === false) {
            var position = MInputMethodQuick.cursorPosition
            var text = MInputMethodQuick.surroundingText.substring(0, position)

            if (position == 0
                    || (position == 1 && text[0] === " ")
                    || (position >= 2 && text[position - 1] === " "
                        && ".?!".indexOf(text[position - 2]) >= 0)) {
                layout.isShifted = true
            } else {
                layout.isShifted = false
            }
        }
    }

    function changeCurrentKeyboard() {
        if(keyboardModel.enabledKeyboards.length == 1) {
            keyboardModel.lastKeyboardLayout = keyboardModel.enabledKeyboards[0]
        }

        var currentLayoutID = keyboardModel.enabledKeyboards.indexOf(keyboardModel.lastKeyboardLayout);
        if(currentLayoutID === keyboardModel.enabledKeyboards.length-1) {
            keyboardModel.lastKeyboardLayout = keyboardModel.enabledKeyboards[0];
        } else {
            keyboardModel.lastKeyboardLayout = keyboardModel.enabledKeyboards[currentLayoutID+1];
        }
    }
}
