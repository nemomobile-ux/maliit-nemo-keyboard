/*
 * Copyright (C) 2018-2025 Chupligin Sergey <neochapay@gmail.com>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

import QtQuick
import QtQuick.Controls
import Nemo
import Nemo.Controls

import Glacier.Keyboard

Page {
    id: keyboardSettingsPlugin

    headerTools: HeaderToolsLayout {
        showBackButton: true;
        title: qsTr("Keyboard")
    }

    KeyboardsLayoutModel{
        id: keyboardModel
    }

    component SectionHeader: Label {
        width: parent.width
        leftPadding: Theme.itemSpacingLarge
        topPadding: Theme.itemSpacingLarge
        color: Theme.accentColor
        font.bold: true
    }

    Flickable {
        id: flickable
        anchors.fill: parent
        contentHeight: column.height

        Column {
            id: column
            width: parent.width

            SectionHeader {
                text: qsTr("Layouts")
            }

            ListViewItemWithActions {
                id: layoutsItem
                width: parent.width
                label: qsTr("Layouts")
                description: keyboardModel.enabledKeyboards.map(function(code) {
                    return keyboardModel.getKeyboardByCode(code).local_name
                }).join(", ")
                iconVisible: false
                onClicked: keyboardSettingsPlugin.StackView.view.push(Qt.resolvedUrl("KeyboardLayouts.qml"))
            }

            SectionHeader {
                text: qsTr("Typing")
            }

            CheckDelegate {
                id: digitRowCheck
                width: parent.width
                text: qsTr("Row of digits")
                checked: keyboardModel.digitRow
                onClicked: keyboardModel.digitRow = checked
            }

            CheckDelegate {
                width: parent.width
                text: qsTr("Word suggestions")
                checked: keyboardModel.wordSuggestions
                onClicked: keyboardModel.wordSuggestions = checked
            }

            CheckDelegate {
                width: parent.width
                text: qsTr("Capital letter at the start of a sentence")
                checked: keyboardModel.sentenceCapitals
                onClicked: keyboardModel.sentenceCapitals = checked
            }

            SectionHeader {
                text: qsTr("Feedback")
            }

            CheckDelegate {
                width: parent.width
                text: qsTr("Vibration on key press")
                checked: keyboardModel.keyVibration
                onClicked: keyboardModel.keyVibration = checked
            }

            CheckDelegate {
                width: parent.width
                text: qsTr("Sound on key press")
                checked: keyboardModel.keySound
                onClicked: keyboardModel.keySound = checked
            }
        }
    }
}
