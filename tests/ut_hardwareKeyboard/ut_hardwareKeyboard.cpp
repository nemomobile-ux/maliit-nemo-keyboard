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

#include "src/hardwarekeyboard.h"

#include <QDir>
#include <QFile>
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QTest>

class HardwareKeyboardTest : public QObject {
    Q_OBJECT

private slots:
    void present_data();
    void present();
    void connectAndDisconnect();

private:
    void addDevice(const QString& root, const QString& path, const QByteArray& keys);
};

void HardwareKeyboardTest::addDevice(const QString& root, const QString& path, const QByteArray& keys)
{
    const QString device = root + QStringLiteral("/devices/") + path;
    QVERIFY(QDir().mkpath(device + QStringLiteral("/capabilities")));
    QFile capabilities(device + QStringLiteral("/capabilities/key"));
    QVERIFY(capabilities.open(QIODevice::WriteOnly));
    capabilities.write(keys + '\n');
    capabilities.close();
    QVERIFY(QDir().mkpath(root + QStringLiteral("/class")));
    QVERIFY(QFile::link(device, root + QStringLiteral("/class/") + QFileInfo(path).fileName()));
}

void HardwareKeyboardTest::present_data()
{
    QTest::addColumn<QString>("path");
    QTest::addColumn<QByteArray>("keys");
    QTest::addColumn<bool>("present");

    const QByteArray keyboard("402000007 ff803078f800d001 feffffdfffcfffff fffffffffffffffe");
    QTest::newRow("keyboard") << "platform/i8042/input/input0" << keyboard << true;
    QTest::newRow("Bluetooth keyboard") << "virtual/misc/uhid/0005/input/input1" << keyboard << true;
    QTest::newRow("uinput") << "virtual/input/input2" << keyboard << false;
    QTest::newRow("power button") << "platform/power/input/input3" << QByteArray("10000000000000 0") << false;
    QTest::newRow("volume buttons") << "platform/lradc/input/input4" << QByteArray("c000000000000 0") << false;
    QTest::newRow("touch screen") << "platform/touch/input/input5" << QByteArray("400 0 0 0 0 0") << false;
    QTest::newRow("no keys") << "platform/sensor/input/input6" << QByteArray("0") << false;
}

void HardwareKeyboardTest::present()
{
    QFETCH(QString, path);
    QFETCH(QByteArray, keys);
    QFETCH(bool, present);

    QTemporaryDir root;
    addDevice(root.path(), path, keys);
    HardwareKeyboard keyboard(root.filePath("class"), root.path());
    QCOMPARE(keyboard.present(), present);
}

void HardwareKeyboardTest::connectAndDisconnect()
{
    QTemporaryDir root;
    QVERIFY(QDir(root.path()).mkdir("dev"));
    HardwareKeyboard keyboard(root.filePath("class"), root.filePath("dev"));
    QSignalSpy spy(&keyboard, &HardwareKeyboard::presentChanged);
    QVERIFY(!keyboard.present());

    addDevice(root.path(), "platform/usb/input/input7", "fffffffffffffffe");
    QFile node(root.filePath("dev/event7"));
    QVERIFY(node.open(QIODevice::WriteOnly));
    QTRY_VERIFY(keyboard.present());

    QVERIFY(QFile::remove(root.filePath("class/input7")));
    QVERIFY(node.remove());
    QTRY_VERIFY(!keyboard.present());
    QCOMPARE(spy.count(), 2);
}

QTEST_GUILESS_MAIN(HardwareKeyboardTest)

#include "ut_hardwareKeyboard.moc"
