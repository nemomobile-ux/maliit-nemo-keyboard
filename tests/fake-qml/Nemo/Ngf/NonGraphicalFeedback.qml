// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQml

// The tests' stand-in for libngf-qt: play() adds the event and its properties to FakeNgf.played
QtObject {
    property string event
    property list<NgfProperty> properties

    function play() {
        const played = { "event": event }
        for (let i = 0; i < properties.length; i++)
            played[properties[i].name] = properties[i].value
        FakeNgf.played.push(played)
    }
}
