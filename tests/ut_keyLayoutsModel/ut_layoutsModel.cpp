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
#include <QDir>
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
static QStringList sourceLayoutCodes()
{
    QStringList codes;
    const QStringList files = QDir(SOURCE_DIR "/layouts").entryList(QStringList() << "*.json", QDir::Files, QDir::Name);
    for (const QString& file : files) {
        codes << file.chopped(5);
    }
    return codes;
}

// Every layout file is in the list, by its code, which is its file name, sorted as on the settings page
void ut_layoutsModel::installedLayouts()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QStringList codes;
    for (int row = 0; row < keyboardModel->rowCount(QModelIndex()); row++) {
        codes << keyboardModel->data(keyboardModel->index(row), Qt::UserRole).toString();
    }
    QVERIFY(codes.contains("sk"));
    QCOMPARE(codes, sourceLayoutCodes());
    delete keyboardModel;
}

void ut_layoutsModel::layout_data()
{
    QTest::addColumn<QString>("code");
    for (const QString& code : sourceLayoutCodes()) {
        QTest::newRow(qPrintable(code)) << code;
    }
}

void ut_layoutsModel::layout()
{
    QFETCH(QString, code);

    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QJsonObject keyboard = keyboardModel->getKeyboardByCode(code);
    delete keyboardModel;

    QCOMPARE(keyboard.value("code").toString(), code);
    QVERIFY(!keyboard.value("name").toString().isEmpty());
    QVERIFY(!keyboard.value("local_name").toString().isEmpty());

    // Each letter has one key; as in InScript, these Bengali and Tamil letters have two
    QString lettersTwice;
    if (code == "bn") {
        lettersTwice = "ব";
    } else if (code == "ta") {
        lettersTwice = "பகதட";
    }
    QStringList letters;
    // Each symbol has one key in its symbol view
    QString symbols[2];
    for (int row = 1; row <= 3; row++) {
        const QString rowName = "row" + QString::number(row);
        const QJsonArray keys = keyboard.value(rowName).toArray();
        const QJsonArray accents = keyboard.value("accents_" + rowName).toArray();
        QVERIFY2(!keys.isEmpty(), qPrintable(rowName));
        // The QML takes the accents of a key by its index
        QCOMPARE(accents.size(), keys.size());
        for (const QJsonValue& key : keys) {
            // The letter (لا in ar has two characters), then one symbol per symbol view
            QVERIFY2(key.toString().size() >= 3, qPrintable(rowName + " key " + key.toString()));
            const QString letter = key.toString().chopped(2);
            for (const QChar character : letter) {
                QVERIFY2(letter.size() == 1 || character.isLetter() || character.isMark(),
                    qPrintable(rowName + " key " + key.toString() + ": the letter is " + letter));
            }
            QVERIFY2(!letters.contains(letter) || lettersTwice.contains(letter),
                qPrintable(rowName + " key " + key.toString() + ": " + letter + " is on two keys"));
            letters << letter;
            for (int view = 0; view < 2; view++) {
                const QChar symbol = key.toString().at(key.toString().size() - 2 + view);
                QVERIFY2(!symbols[view].contains(symbol),
                    qPrintable(rowName + " key " + key.toString() + ": " + symbol + " is twice in symbol view "
                        + QString::number(view + 1)));
                symbols[view] += symbol;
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
