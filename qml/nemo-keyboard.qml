/*
 * This file is part of Maliit plugins
 *
 * Copyright (C) 2011 Nokia Corporation and/or its subsidiary(-ies). All rights reserved.
 * Copyright (C) 2021-2023 Chupligin Sergey <neochapay@gmail.com>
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
import Nemo.Configuration
import Glacier.Keyboard

Item {
    id: canvas

    width: MInputMethodQuick.screenWidth
    height: MInputMethodQuick.screenHeight
    //width: Screen.desktopAvailableWidth
    //height: Screen.desktopAvailableHeight

    property bool portraitRotated: width > height
    property bool portraitLayout: portraitRotated ?
                                      (MInputMethodQuick.appOrientation == 90 || MInputMethodQuick.appOrientation == 270) :
                                      (MInputMethodQuick.appOrientation == 0 || MInputMethodQuick.appOrientation == 180)

    // The user swiped the keyboard down, or a hardware keyboard is connected. The field keeps the focus; the handle
    // brings the keyboard back.
    property bool collapsed: hardwareKeyboard.present
    property bool shown: MInputMethodQuick.active && !collapsed

    onShownChanged: {
        if (shown) {
            hideAnimation.stop()
            showAnimation.start()
        } else {
            showAnimation.stop()
            hideAnimation.start()
        }
    }

    HardwareKeyboard {
        id: hardwareKeyboard
    }

    // "Window animation" in the Desktop settings
    ConfigurationValue {
        id: windowAnimation
        key: "/home/glacier/homeScreen/windowAnimation"
        defaultValue: true
    }
    property int slideDuration: windowAnimation.value ? 500 : 0

    function resetCollapsed() {
        collapsed = Qt.binding(function() { return hardwareKeyboard.present })
    }

    // Only the handle takes touches while the keyboard is hidden
    function updateHandleRegion() {
        if (shown || hideAnimation.running)
            return

        var region = handle.visible ? handle.mapToItem(canvas, 0, 0, handle.width, handle.height) : Qt.rect(0, 0, 0, 0)
        MInputMethodQuick.setScreenRegion(region)
    }

    function updateIMArea() {
        if (!shown)
            return

        var x = 0, y = 0, width = 0, height = 0;
        var angle = MInputMethodQuick.appOrientation

        switch (angle) {
        case 0:
            y = MInputMethodQuick.screenHeight - keyboard.height
        case 180:
            x = (MInputMethodQuick.screenWidth - vkb_landscape.width) / 2
            width = keyboard.width
            height = keyboard.height

            break;

        case 270:
            x = MInputMethodQuick.screenWidth - keyboard.height
        case 90:
            y = (MInputMethodQuick.screenHeight - vkb_portrait.width) / 2
            width = keyboard.height
            height = keyboard.width
            break;
        }

        MInputMethodQuick.setInputMethodArea(Qt.rect(x, y, width, height))
        MInputMethodQuick.setScreenRegion(Qt.rect(x, y, width, height))
    }

    Item {
        // container at the of current orientation. allows actual keyboard to show relative to that.
        id: root

        property bool landscape: MInputMethodQuick.appOrientation == 90 || MInputMethodQuick.appOrientation == 270

        width: landscape ? parent.height : parent.width
        height: 1
        transformOrigin: Item.TopLeft
        onRotationChanged: {
            updateIMArea()
            updateHandleRegion()
        }
        rotation: MInputMethodQuick.appOrientation
        x: MInputMethodQuick.appOrientation == 180 || MInputMethodQuick.appOrientation == 270
           ? parent.width : 0
        y: MInputMethodQuick.appOrientation == 0 || MInputMethodQuick.appOrientation == 270
           ? parent.height : 0

        KeyboardBase {
            id: keyboard
            layout: root.landscape ? vkb_landscape : vkb_portrait
            width: root.landscape ? MInputMethodQuick.screenHeight : MInputMethodQuick.screenWidth
            // Without the suggestion bar (a fifth of the height) the keyboard is as high as its keys
            height: (root.landscape ? canvas.width/2 : canvas.height/3) * (keyboard.suggestionBar ? 1 : 4/5)
            anchors.horizontalCenter: parent.horizontalCenter

            portraitMode: portraitLayout

            onHeightChanged: {
                if (canvas.shown) {
                    y = -height
                    canvas.updateIMArea()
                }
            }
            onSwipedDown: canvas.collapsed = true

            Component.onCompleted: {
                keyboard.setKeyboardLayout()
            }

            KeyboardLandscape {
                id: vkb_landscape
                visible: keyboard.layout == vkb_landscape && !keyboard.specialKeyboard
            }

            KeyboardPortrait {
                id: vkb_portrait
                visible: keyboard.layout == vkb_portrait && !keyboard.specialKeyboard
            }

            KeyboardDigits{
                id: vkb_digits
                visible: MInputMethodQuick.contentType == 1 || MInputMethodQuick.contentType == 2
            }

            Connections {
                target: MInputMethodQuick
                function onActiveChanged() {
                    if (!MInputMethodQuick.active)
                        canvas.resetCollapsed()
                }
                function onFocusTargetChanged(activeEditor) {
                    if (activeEditor)
                        canvas.resetCollapsed()
                }
                function onContentTypeChanged() {
                    keyboard.setKeyboardLayout()
                }
            }

            function setKeyboardLayout() {
                if(MInputMethodQuick.contentType == 1 || MInputMethodQuick.contentType == 2) {
                    //Digits and Phone
                    keyboard.layout = vkb_digits
                } else {
                    //Other
                    if(root.landscape) {
                        keyboard.layout = vkb_landscape
                    } else {
                        keyboard.layout = vkb_portrait
                    }
                }
            }

            SequentialAnimation {
                id: hideAnimation

                ScriptAction {
                    script: MInputMethodQuick.setInputMethodArea(Qt.rect(0, 0, 0, 0))
                }

                NumberAnimation {
                    target: keyboard
                    property: "y"
                    to: 0
                    duration: canvas.slideDuration
                    easing.type: Easing.InOutCubic
                }

                ScriptAction {
                    script: {
                        keyboard.resetKeyboard();
                    }
                }

                onStopped: canvas.updateHandleRegion()
            }

            SequentialAnimation {
                id: showAnimation

                ScriptAction {
                    script: {
                        canvas.visible = true // framework currently initially hides. Make sure visible
                        updateIMArea()
                    }
                }

                NumberAnimation {
                    target: keyboard
                    property: "y"
                    to: -keyboard.height
                    duration: canvas.slideDuration
                    easing.type: Easing.InOutCubic
                }
            }
        }

        Rectangle {
            id: handle
            visible: MInputMethodQuick.active && canvas.collapsed
            width: Theme.itemWidthMedium
            height: Theme.itemHeightMedium
            y: -height
            anchors.horizontalCenter: parent.horizontalCenter
            color: Theme.backgroundColor
            onVisibleChanged: canvas.updateHandleRegion()

            Rectangle {
                anchors.centerIn: parent
                width: parent.width / 2
                height: Theme.itemSpacingExtraSmall
                radius: height / 2
                color: Theme.accentColor
            }

            MouseArea {
                property real pressY

                anchors.fill: parent
                onPressed: (mouse) => pressY = mouse.y
                onPositionChanged: (mouse) => {
                    if (pressY - mouse.y > Qt.styleHints.startDragDistance)
                        canvas.collapsed = false
                }
                onClicked: canvas.collapsed = false
            }
        }

        Component.onCompleted: {
            MInputMethodQuick.actionKeyOverride.setDefaultIcon("icon-m-input-methods-enter.svg")
            MInputMethodQuick.actionKeyOverride.setDefaultLabel("")
        }
    }
}

