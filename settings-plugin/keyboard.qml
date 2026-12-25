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
import Nemo
import Nemo.Controls

import Glacier.Controls.Settings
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

    RightCheckBox {
        id: digitRowCheck
        width: parent.width
        anchors{
            top: parent.top
            topMargin: Theme.itemSpacingLarge
        }
        label: qsTr("Row of digits")
        checked: keyboardModel.digitRow
        onClicked: keyboardModel.digitRow = checked
    }

    ListView{
        id: keyboardList
        width: parent.width
        height: parent.height - digitRowCheck.height - Theme.itemSpacingLarge

        model: keyboardModel

        anchors{
            top: digitRowCheck.bottom
            left: parent.left
        }

        delegate: ListViewItemWithActions {
            selected: is_enabled
            label: local_name + " (" + name +")"
            showNext: false
            iconVisible: false
            onClicked: {
                keyboardModel.setKeyboardLayoutEnabled(code, !is_enabled)
            }
        }
    }
}
