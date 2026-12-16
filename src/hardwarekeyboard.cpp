/*
 * Copyright (C) 2026 Nemo Mobile contributors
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

#include "hardwarekeyboard.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>

HardwareKeyboard::HardwareKeyboard(QObject* parent)
    : HardwareKeyboard(QStringLiteral("/sys/class/input"), QStringLiteral("/dev/input"), parent)
{
}

HardwareKeyboard::HardwareKeyboard(const QString& sysPath, const QString& devPath, QObject* parent)
    : QObject(parent)
    , m_sysPath(sysPath)
    , m_present(false)
{
    // The kernel creates the device in /sys before udev creates the node in /dev
    m_watcher.addPath(devPath);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, &HardwareKeyboard::update);
    update();
}

bool HardwareKeyboard::present() const
{
    return m_present;
}

void HardwareKeyboard::update()
{
    bool present = false;
    const QStringList devices = QDir(m_sysPath).entryList(QStringList(QStringLiteral("input*")), QDir::Dirs | QDir::NoDotAndDotDot);
    for (const QString& device : devices) {
        if (isKeyboard(m_sysPath + QLatin1Char('/') + device)) {
            present = true;
            break;
        }
    }

    if (m_present != present) {
        m_present = present;
        emit presentChanged();
    }
}

bool HardwareKeyboard::isKeyboard(const QString& device) const
{
    // Devices that a program made with uinput; Bluetooth keyboards are in /devices/virtual/misc/uhid
    if (QFileInfo(device).canonicalFilePath().contains(QLatin1String("/devices/virtual/input/"))) {
        return false;
    }

    QFile capabilities(device + QStringLiteral("/capabilities/key"));
    if (!capabilities.open(QIODevice::ReadOnly)) {
        return false;
    }

    // The last word has the lowest key codes. The same rule as in udev: a keyboard has all keys from Esc to S.
    // Volume and power buttons, headsets and touch screens have only some of them.
    const quint64 mask = 0xfffffffe;
    const quint64 keys = capabilities.readAll().trimmed().split(' ').last().toULongLong(nullptr, 16);
    return (keys & mask) == mask;
}
