/*
 * This file is part of Maliit plugins
 * Copyright (C) 2022-2025 Chupligin Sergey (NeoChapay) <neochapay@gmail.com>
 * Copyright (C) 2011 Nokia Corporation and/or its subsidiary(-ies). All rights reserved.
 *
 * Contact: Jakub Pavelek <jpavelek@live.com>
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

KeyBase  {
    id: aCharKey

    property string caption
    property string captionShifted
    property string symView
    property string symView2
    property string accents
    // The accents in the case of the letter, one cell each: a letter without a single capital (ß, "SS") stays
    readonly property string accentCaptions: isShifted ? Array.from(accents).map(function(letter) {
        const capital = letter.toUpperCase()
        return capital.length === 1 ? capital : letter
    }).join("") : accents
    // The popup with the accents shows while the key is held. The finger chooses one of them: the letter itself at
    // first, none when the finger leaves the key and the popup.
    readonly property bool accentsOpen: showMore.visible
    property int accentIndex: -1
    readonly property string accentText: accentIndex >= 0 ? accentCaptions[accentIndex] : ""
    // Near the right edge of the keyboard the accents go from the key to the left
    property bool accentsRightToLeft
    text: (inSymView && symView.length) > 0 ? (inSymView2 ? symView2 : symView)
                                            : (isShifted ? captionShifted : caption)
    label: keyboard.layoutModel.keyLabel(text)
    key: Qt.Key_Multi_key
    // The magnified letter would cover the accents
    showPopper: !accentsOpen

    onPressedChanged: {
        if (!pressed) {
            showMore.visible = false
        }
    }

    Rectangle {
        id: background
        objectName: "keyBackground"
        color: parent.pressed ? Theme.fillDarkColor : Theme.fillColor
        anchors.fill: parent
        anchors.leftMargin: leftPadding
        anchors.rightMargin: rightPadding
        anchors.topMargin: topPadding
        anchors.bottomMargin: bottomPadding
    }

    Text {
        id: key_label
        // A letter with marks, such as the Tamil ௌ, gets smaller to fit the key
        anchors.fill: background
        fontSizeMode: Text.HorizontalFit
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.fontFamily
        font.styleName: Theme.fontStyleName
        font.pixelSize: aCharKey.height*0.5
        color:Theme.textColor
        text: aCharKey.label
    }

    Connections{
        target: MInputMethodQuick
        function onActiveChanged() {
            showMore.visible = false
        }
    }

    function showMeMore() {
        if (accents != "" && !inSymView) {
            accentsRightToLeft = mapToItem(keyboard, 0, 0).x + width * accents.length > keyboard.width
            accentIndex = 0
            showMore.visible = true
        }
    }

    // x and y in the coordinates of the key. The cells are as wide as the key and start above it.
    function selectAccent(x, y) {
        if (y < -2 * height || y > 2 * height) {
            accentIndex = -1
            return
        }
        var cell = Math.floor((accentsRightToLeft ? width - x : x) / width)
        accentIndex = Math.max(0, Math.min(accentCaptions.length - 1, cell))
    }

    Rectangle {
        id: showMore
        objectName: "accentPopup"
        height: aCharKey.height
        width: aCharKey.width * aCharKey.accents.length
        x: aCharKey.accentsRightToLeft ? aCharKey.width - width : 0
        y: -height
        color: Theme.fillDarkColor
        visible: false

        Rectangle {
            objectName: "accentHighlight"
            visible: aCharKey.accentIndex >= 0
            width: aCharKey.width
            height: parent.height
            x: aCharKey.accentsRightToLeft ? parent.width - (aCharKey.accentIndex + 1) * width
                                           : aCharKey.accentIndex * width
            color: Theme.accentColor
        }

        Row {
            objectName: "accentRow"
            layoutDirection: aCharKey.accentsRightToLeft ? Qt.RightToLeft : Qt.LeftToRight
            anchors.fill: parent
            Repeater{
                model: accentCaptions.length
                delegate: Text{
                    width: aCharKey.width
                    height: aCharKey.height
                    text: keyboard.layoutModel.keyLabel(accentCaptions[index])
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.family: Theme.fontFamily
                    font.styleName: Theme.fontStyleName
                    font.pixelSize: aCharKey.height*0.5
                    color:Theme.textColor
                }
            }
        }
    }
}

