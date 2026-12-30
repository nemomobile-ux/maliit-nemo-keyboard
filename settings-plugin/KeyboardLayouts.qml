// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import Nemo
import Nemo.Controls

import Glacier.Keyboard

// The layouts the keyboard switches between
Page {
    id: layoutsPage

    headerTools: HeaderToolsLayout {
        showBackButton: true;
        title: qsTr("Layouts")
    }

    KeyboardsLayoutModel {
        id: keyboardModel
    }

    ListView {
        id: keyboardList
        anchors.fill: parent
        model: keyboardModel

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
