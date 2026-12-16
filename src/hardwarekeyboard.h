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

#ifndef HARDWAREKEYBOARD_H
#define HARDWAREKEYBOARD_H

#include <QFileSystemWatcher>
#include <QObject>
#include <QString>

// Tells whether a keyboard is connected: built in, in a case, over USB or over Bluetooth
class HardwareKeyboard : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool present READ present NOTIFY presentChanged)

public:
    explicit HardwareKeyboard(QObject* parent = nullptr);
    HardwareKeyboard(const QString& sysPath, const QString& devPath, QObject* parent = nullptr);

    bool present() const;

signals:
    void presentChanged();

private slots:
    void update();

private:
    bool isKeyboard(const QString& device) const;

    QString m_sysPath;
    QFileSystemWatcher m_watcher;
    bool m_present;
};

#endif // HARDWAREKEYBOARD_H
