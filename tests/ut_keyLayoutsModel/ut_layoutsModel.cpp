/*
 * Copyright (C) 2025 Chupligin Sergey <neochapay@gmail.com>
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

#include "ut_layoutsModel.h"
#include <MDConfItem>
#include <QJsonArray>
#include <QJsonObject>
#include <QtTest/QtTest>
#include <src/keyboardslayoutmodel.h>

void ut_layoutsModel::init()
{
    MDConfItem enabledLayoutConfigItem("/tests/glacier/keyboard/enabledLayouts");
    MDConfItem lastKeyboardLayout("/tests/glacier/keyboard/lastKeyboard");
    enabledLayoutConfigItem.unset();
    lastKeyboardLayout.unset();
    // Wait until dconf has written the values: the model reads them through its own client
    enabledLayoutConfigItem.sync();
    lastKeyboardLayout.sync();
}

void ut_layoutsModel::enableKeyboardLayout()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QCOMPARE(false, keyboardModel->isKeyboardLayoutEnabled("FF"));
    // MDConfItem gets its own changes through the event loop: the QTRY macros run it
    keyboardModel->setKeyboardLayoutEnabled("FF", true);
    QTRY_COMPARE(keyboardModel->isKeyboardLayoutEnabled("FF"), true);
    keyboardModel->setKeyboardLayoutEnabled("XX", false);
    QCOMPARE(true, keyboardModel->isKeyboardLayoutEnabled("FF"));
    keyboardModel->setKeyboardLayoutEnabled("FF", false);
    QTRY_COMPARE(keyboardModel->isKeyboardLayoutEnabled("FF"), false);
    delete keyboardModel;
}

void ut_layoutsModel::enabledKeyboards()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QCOMPARE(1, keyboardModel->enabledKeyboards().count());
    delete keyboardModel;
}

void ut_layoutsModel::lastLeyboardLayout()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QCOMPARE("en", keyboardModel->lastKeyboardLayout());
    keyboardModel->setLastKeyboardLayout("FF");
    QCOMPARE("en", keyboardModel->lastKeyboardLayout());
    keyboardModel->setKeyboardLayoutEnabled("FF", true);
    QTRY_COMPARE(keyboardModel->isKeyboardLayoutEnabled("FF"), true);
    keyboardModel->setLastKeyboardLayout("FF");
    QTRY_COMPARE(keyboardModel->lastKeyboardLayout(), QString("FF"));
    keyboardModel->setKeyboardLayoutEnabled("FF", false);
    QTRY_COMPARE(keyboardModel->lastKeyboardLayout(), QString("en"));
    delete keyboardModel;
}

// The model reads the layouts of the source tree: KEYBOARD_PREFIX_PATH is set in CMakeLists.txt
static const QStringList installedCodes = { "cs", "de", "en", "es", "fi", "fr", "it", "nl", "pl", "pt", "ru", "sk",
    "sv", "uk" };

void ut_layoutsModel::installedLayouts()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QStringList codes;
    for (int row = 0; row < keyboardModel->rowCount(QModelIndex()); row++) {
        codes << keyboardModel->data(keyboardModel->index(row), Qt::UserRole).toString();
    }
    QCOMPARE(codes, installedCodes);
    delete keyboardModel;
}

void ut_layoutsModel::layout_data()
{
    QTest::addColumn<QString>("code");
    QTest::addColumn<QString>("row1");
    QTest::addColumn<QString>("row2");
    QTest::addColumn<QString>("row3");

    QTest::newRow("cs") << QString("cs") << QString("qwertzuiop") << QString("asdfghjkl") << QString("yxcvbnm");
    QTest::newRow("de") << QString("de") << QString("qwertzuiopü") << QString("asdfghjklöä") << QString("yxcvbnm");
    QTest::newRow("en") << QString("en") << QString("qwertyuiop") << QString("asdfghjkl") << QString("zxcvbnm");
    QTest::newRow("es") << QString("es") << QString("qwertyuiop") << QString("asdfghjklñ") << QString("zxcvbnm");
    QTest::newRow("fi") << QString("fi") << QString("qwertyuiopå") << QString("asdfghjklöä") << QString("zxcvbnm");
    QTest::newRow("fr") << QString("fr") << QString("azertyuiop") << QString("qsdfghjklm") << QString("wxcvbn'");
    QTest::newRow("it") << QString("it") << QString("qwertyuiop") << QString("asdfghjkl") << QString("zxcvbnm");
    QTest::newRow("nl") << QString("nl") << QString("qwertyuiop") << QString("asdfghjkl") << QString("zxcvbnm");
    QTest::newRow("pl") << QString("pl") << QString("qwertyuiop") << QString("asdfghjkl") << QString("zxcvbnm");
    QTest::newRow("pt") << QString("pt") << QString("qwertyuiop") << QString("asdfghjkl") << QString("zxcvbnm");
    QTest::newRow("ru") << QString("ru") << QString("йцукенгшщзх") << QString("фывапролджэ") << QString("ячсмитьбю");
    QTest::newRow("sk") << QString("sk") << QString("qwertzuiop") << QString("asdfghjkl") << QString("yxcvbnm");
    QTest::newRow("sv") << QString("sv") << QString("qwertyuiopå") << QString("asdfghjklöä") << QString("zxcvbnm");
    QTest::newRow("uk") << QString("uk") << QString("йцукенгшщзх") << QString("фівапролджє") << QString("ячсмитьбю");
}

void ut_layoutsModel::layout()
{
    QFETCH(QString, code);
    QFETCH(QString, row1);
    QFETCH(QString, row2);
    QFETCH(QString, row3);

    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QJsonObject keyboard = keyboardModel->getKeyboardByCode(code);
    delete keyboardModel;

    QCOMPARE(keyboard.value("code").toString(), code);
    QVERIFY(!keyboard.value("name").toString().isEmpty());
    QVERIFY(!keyboard.value("local_name").toString().isEmpty());

    const QStringList rows = { row1, row2, row3 };
    for (int row = 0; row < rows.size(); row++) {
        const QString rowName = "row" + QString::number(row + 1);
        const QJsonArray keys = keyboard.value(rowName).toArray();
        const QJsonArray accents = keyboard.value("accents_" + rowName).toArray();
        QString letters;
        for (const QJsonValue& key : keys) {
            // The letter, then the symbols of the two symbol views
            QCOMPARE(key.toString().size(), 3);
            letters += key.toString().at(0);
        }
        QCOMPARE(letters, rows.at(row));
        // The QML takes the accents of a key by its index
        QCOMPARE(accents.size(), keys.size());
        for (int i = 0; i < accents.size(); i++) {
            const QString keyAccents = accents.at(i).toString();
            // The popup starts with the letter itself
            if (!keyAccents.isEmpty()) {
                QVERIFY2(keyAccents.size() > 1 && keyAccents.at(0) == letters.at(i),
                    qPrintable(rowName + " key " + letters.at(i) + ": " + keyAccents));
            }
        }
    }
}

void ut_layoutsModel::cleanup()
{
    MDConfItem enabledLayoutConfigItem("/tests/glacier/keyboard/enabledLayouts");
    MDConfItem lastKeyboardLayout("/tests/glacier/keyboard/lastKeyboard");
    enabledLayoutConfigItem.unset();
    lastKeyboardLayout.unset();
    // Wait until dconf has written the values: the model reads them through its own client
    enabledLayoutConfigItem.sync();
    lastKeyboardLayout.sync();
}

QTEST_MAIN(ut_layoutsModel)
