/*
 * This file is part of Maliit Plugins
 * Copyright (C) 2022-2025 Chupligin Sergey (NeoChapay) <neochapay@gmail.com>
 * Copyright (C) 2011 Nokia Corporation and/or its subsidiary(-ies). All rights reserved.
 *
 * Contact: Mohammad Anwari <Mohammad.Anwari@nokia.com>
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
import Nemo

Column {
    id: keyArea

    width: parent.width
    height: parent.height

    property bool isShifted
    property bool isShiftLocked
    property bool inSymView
    property bool inSymView2

    property variant keyboardLayout: keyboard.keyboardLayout
    property var enabledKeyboards: keyboard.enabledKeyboards

    topPadding: Theme.itemSpacingExtraSmall
    bottomPadding: topPadding
    leftPadding: Theme.itemSpacingExtraSmall/2
    rightPadding: leftPadding

    // Four rows, one more with the digit row, one more with the accent row (row0)
    property int keyHeight: (keyArea.height - topPadding - bottomPadding)
                            / ((keyboard.digitRowShown ? 5 : 4) + (keyboardLayout["row0"] ? 1 : 0))

    property int totalCharButtons: Math.max(keyboardLayout["row1"].length, keyboardLayout["row2"].length, keyboardLayout["row3"].length)
    property int keyWidth: (keyArea.width-leftPadding*(totalCharButtons+1))/totalCharButtons
    // Shift and Backspace beside the third row take the rest of the width, at most an eighth each
    property real sideKeyWidth: Math.min(keyArea.width / 8, (keyArea.width - keyboardLayout["row3"].length
                                                             * keyArea.width / totalCharButtons) / 2)

    function changeCurrentKeyboard() {
        keyboard.changeCurrentKeyboard()
    }

    Row { //Row of the digits, from the layout
        anchors.horizontalCenter: parent.horizontalCenter
        visible: keyboard.digitRowShown
        Repeater {
            model: keyboardLayout["digits"]
            LandscapeCharacterKey {
                caption: modelData
                captionShifted: modelData
            }
        }
    }

    Row { //Row of the accented letters, in the layouts that have one
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: keyboardLayout["row0"] ? keyboardLayout["row0"] : []
            LandscapeCharacterKey {
                caption: modelData
                captionShifted: modelData.toUpperCase()
                accents: keyboardLayout["accents_row0"][index]
            }
        }
    }

    Row { //Row 1
        anchors.horizontalCenter: parent.horizontalCenter

        Repeater {
            model: keyboardLayout["row1"]
            LandscapeCharacterKey {
                // A key: its letter (لا in ar has two characters), then one symbol per symbol view
                caption: keyboardLayout["row1"][index].slice(0, -2)
                captionShifted: keyboardLayout["row1"][index].slice(0, -2).toUpperCase()
                symView: keyboardLayout["row1"][index].slice(-2, -1)
                symView2: keyboardLayout["row1"][index].slice(-1)
                accents: keyboardLayout["accents_row1"][index]
            }
        }
    } //end Row1

    Row { //Row 2
        anchors.horizontalCenter: parent.horizontalCenter

        Repeater {
            model: keyboardLayout["row2"]
            LandscapeCharacterKey {
                caption: keyboardLayout["row2"][index].slice(0, -2)
                captionShifted: keyboardLayout["row2"][index].slice(0, -2).toUpperCase()
                symView: keyboardLayout["row2"][index].slice(-2, -1)
                symView2: keyboardLayout["row2"][index].slice(-1)
                accents: keyboardLayout["accents_row2"][index]
            }
        }
    } //end Row2

    Row { //Row 3
        anchors.horizontalCenter: parent.horizontalCenter

        ShiftKey {
            width: sideKeyWidth
            height: keyHeight
            topPadding: keyArea.topPadding
            leftPadding: keyArea.leftPadding
            rightPadding: keyArea.rightPadding
            bottomPadding: keyArea.bottomPadding
            landscape: true
        }

        Repeater {
            model: keyboardLayout["row3"]
            LandscapeCharacterKey {
                caption: keyboardLayout["row3"][index].slice(0, -2)
                captionShifted: keyboardLayout["row3"][index].slice(0, -2).toUpperCase()
                symView: keyboardLayout["row3"][index].slice(-2, -1)
                symView2: keyboardLayout["row3"][index].slice(-1)
                accents: keyboardLayout["accents_row3"][index]
            }
        }

        BackspaceKey {
            width: sideKeyWidth
            height: keyHeight
            topPadding: keyArea.topPadding
            leftPadding: keyArea.leftPadding
            rightPadding: keyArea.rightPadding
            bottomPadding: keyArea.bottomPadding
            landscape: true
        }
    } //end Row3

    Row { //Row 4
        anchors.horizontalCenter: parent.horizontalCenter

        SymbolKey {
            width: keyArea.width / 8
            height: keyHeight
            topPadding: keyArea.topPadding
            leftPadding: keyArea.leftPadding
            rightPadding: keyArea.rightPadding
            bottomPadding: keyArea.bottomPadding
        }

        FunctionKey{
            id: switchKey
            width: keyArea.width / 10
            height: keyHeight
            icon: "image://theme/globe"
            onClicked: {
                keyArea.changeCurrentKeyboard();
            }
            visible: enabledKeyboards.length > 1
        }


        LandscapeCharacterKey {
            width: keyArea.width / 10
            caption: keyboard.commaKeyCaption
            captionShifted: keyboard.commaKeyCaption
        }
        LandscapeCharacterKey {
            // The rest of the row
            width: keyArea.width - 2 * keyArea.width / 8 - (switchKey.visible ? 3 : 2) * keyArea.width / 10
            caption: keyboardLayout["local_name"]
            captionShifted: keyboardLayout["local_name"]
            key: Qt.Key_Space
            showPopper: false
        }
        LandscapeCharacterKey {
            width: keyArea.width / 10
            caption: "."
            captionShifted: "."
        }

        EnterKeyItem {
            id: entKey
            width: keyArea.width / 8
            height: keyHeight
            topPadding: keyArea.topPadding
            leftPadding: keyArea.leftPadding
            rightPadding: keyArea.rightPadding
        }

    } //end Row4
}

