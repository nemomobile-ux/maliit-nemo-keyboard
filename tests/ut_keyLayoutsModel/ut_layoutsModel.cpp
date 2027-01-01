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
#include <QTemporaryDir>
#include <QtTest/QtTest>
#include <src/keyboardslayoutmodel.h>

void ut_layoutsModel::init()
{
    MDConfItem enabledLayoutConfigItem("/tests/glacier/keyboard/enabledLayouts");
    MDConfItem lastKeyboardLayout("/tests/glacier/keyboard/lastKeyboard");
    MDConfItem digitRow("/tests/glacier/keyboard/digitRow");
    enabledLayoutConfigItem.unset();
    lastKeyboardLayout.unset();
    digitRow.unset();
    // Wait until dconf has written the values: the model reads them through its own client
    enabledLayoutConfigItem.sync();
    lastKeyboardLayout.sync();
    digitRow.sync();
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

// Turning a layout on or off changes its row only: a reset would scroll the settings list to the top
void ut_layoutsModel::enableKeepsRows()
{
    KeyboardsLayoutModel keyboardModel;
    const QModelIndexList found = keyboardModel.match(keyboardModel.index(0), Qt::UserRole, "de");
    QCOMPARE(found.size(), 1);
    const int row = found.first().row();
    QSignalSpy reset(&keyboardModel, &QAbstractItemModel::modelReset);
    QSignalSpy changed(&keyboardModel, &QAbstractItemModel::dataChanged);

    keyboardModel.setKeyboardLayoutEnabled("de", true);
    QTRY_VERIFY(changed.count() > 0);
    QCOMPARE(keyboardModel.data(keyboardModel.index(row), Qt::UserRole + 9).toBool(), true);
    keyboardModel.setKeyboardLayoutEnabled("de", false);
    QTRY_COMPARE(keyboardModel.data(keyboardModel.index(row), Qt::UserRole + 9).toBool(), false);
    QCOMPARE(reset.count(), 0);
}

void ut_layoutsModel::enabledKeyboards()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QCOMPARE(1, keyboardModel->enabledKeyboards().count());
    delete keyboardModel;
}

// The digit row is off at first; the setting keeps the value for the keyboard, which has its own model
void ut_layoutsModel::digitRow()
{
    KeyboardsLayoutModel settingsModel;
    KeyboardsLayoutModel keyboardModel;
    QCOMPARE(settingsModel.digitRow(), false);
    QSignalSpy changed(&keyboardModel, &KeyboardsLayoutModel::digitRowChanged);
    settingsModel.setDigitRow(true);
    QCOMPARE(settingsModel.digitRow(), true);
    QTRY_COMPARE(keyboardModel.digitRow(), true);
    QVERIFY(changed.count() > 0);
    settingsModel.setDigitRow(false);
    QTRY_COMPARE(keyboardModel.digitRow(), false);
}

void ut_layoutsModel::lastLeyboardLayout()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QCOMPARE("en", keyboardModel->lastKeyboardLayout());
    keyboardModel->setLastKeyboardLayout("de");
    QCOMPARE("en", keyboardModel->lastKeyboardLayout());
    keyboardModel->setKeyboardLayoutEnabled("de", true);
    QTRY_COMPARE(keyboardModel->isKeyboardLayoutEnabled("de"), true);
    keyboardModel->setLastKeyboardLayout("de");
    QTRY_COMPARE(keyboardModel->lastKeyboardLayout(), QString("de"));
    keyboardModel->setKeyboardLayoutEnabled("de", false);
    QTRY_COMPARE(keyboardModel->lastKeyboardLayout(), QString("en"));
    delete keyboardModel;
}

// The settings let the user turn off any layout; the last one stays on, the keyboard needs a layout
void ut_layoutsModel::keepLastLayout()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QTRY_COMPARE(keyboardModel->enabledKeyboards(), QStringList({ "en" }));
    keyboardModel->setKeyboardLayoutEnabled("en", false);
    // A change would come through the event loop
    QTest::qWait(200);
    QCOMPARE(keyboardModel->enabledKeyboards(), QStringList({ "en" }));
    QCOMPARE(keyboardModel->lastKeyboardLayout(), QString("en"));
    delete keyboardModel;
}

// The keyboard needs keys: an empty list or layouts that are not installed give the English layout
void ut_layoutsModel::missingLayouts_data()
{
    QTest::addColumn<QString>("enabled");
    QTest::addColumn<QString>("last");
    QTest::addColumn<QStringList>("keyboards");
    QTest::addColumn<QString>("shown");
    QTest::newRow("empty") << "" << "" << QStringList({ "en" }) << "en";
    QTest::newRow("not installed") << "xx;yy" << "xx" << QStringList({ "en" }) << "en";
    QTest::newRow("one not installed") << "de;xx;cs" << "xx" << QStringList({ "de", "cs" }) << "de";
    QTest::newRow("last not enabled") << "de;cs" << "ru" << QStringList({ "de", "cs" }) << "de";
}

void ut_layoutsModel::missingLayouts()
{
    QFETCH(QString, enabled);
    QFETCH(QString, last);
    QFETCH(QStringList, keyboards);
    QFETCH(QString, shown);
    MDConfItem enabledLayoutConfigItem("/tests/glacier/keyboard/enabledLayouts");
    MDConfItem lastKeyboardLayout("/tests/glacier/keyboard/lastKeyboard");
    enabledLayoutConfigItem.set(enabled);
    lastKeyboardLayout.set(last);
    enabledLayoutConfigItem.sync();
    lastKeyboardLayout.sync();

    KeyboardsLayoutModel keyboardModel;
    QTRY_COMPARE(keyboardModel.enabledKeyboards(), keyboards);
    QCOMPARE(keyboardModel.lastKeyboardLayout(), shown);
    QVERIFY(!keyboardModel.getKeyboardByCode(keyboardModel.lastKeyboardLayout()).isEmpty());
}

// The model reads each layout file when it is made, not again for every row or layout switch
void ut_layoutsModel::readFilesOnce()
{
    QTemporaryDir prefix;
    const QString layoutsDir = prefix.path() + "/usr/share/glacier-keyboard/layouts";
    QVERIFY(QDir().mkpath(layoutsDir));
    QVERIFY(QFile::copy(qEnvironmentVariable("KEYBOARD_PREFIX_PATH") + "/usr/share/glacier-keyboard/layouts/en.json",
        layoutsDir + "/en.json"));

    const QByteArray sourcePrefix = qgetenv("KEYBOARD_PREFIX_PATH");
    qputenv("KEYBOARD_PREFIX_PATH", prefix.path().toUtf8());
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    qputenv("KEYBOARD_PREFIX_PATH", sourcePrefix);
    QVERIFY(QFile::remove(layoutsDir + "/en.json"));

    QCOMPARE(keyboardModel->rowCount(QModelIndex()), 1);
    QCOMPARE(keyboardModel->data(keyboardModel->index(0), Qt::UserRole).toString(), QString("en"));
    QCOMPARE(keyboardModel->getKeyboardByCode("en").value("row1").toArray().size(), 10);
    delete keyboardModel;
}

// A file that is not a layout (not JSON, or not an object) is left out of the list; the others still load
void ut_layoutsModel::brokenLayoutFile()
{
    QTemporaryDir prefix;
    const QString layoutsDir = prefix.path() + "/usr/share/glacier-keyboard/layouts";
    QVERIFY(QDir().mkpath(layoutsDir));
    QVERIFY(QFile::copy(qEnvironmentVariable("KEYBOARD_PREFIX_PATH") + "/usr/share/glacier-keyboard/layouts/en.json",
        layoutsDir + "/en.json"));
    QFile broken(layoutsDir + "/aa.json");
    QVERIFY(broken.open(QIODevice::WriteOnly));
    broken.write("{ \"code\" : \"aa\", ");
    broken.close();
    QFile array(layoutsDir + "/ab.json");
    QVERIFY(array.open(QIODevice::WriteOnly));
    array.write("[]");
    array.close();

    const QByteArray sourcePrefix = qgetenv("KEYBOARD_PREFIX_PATH");
    qputenv("KEYBOARD_PREFIX_PATH", prefix.path().toUtf8());
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    qputenv("KEYBOARD_PREFIX_PATH", sourcePrefix);

    QCOMPARE(keyboardModel->rowCount(QModelIndex()), 1);
    QCOMPARE(keyboardModel->data(keyboardModel->index(0), Qt::UserRole).toString(), QString("en"));
    QCOMPARE(keyboardModel->getKeyboardByCode("en").value("row1").toArray().size(), 10);
    QVERIFY(keyboardModel->getKeyboardByCode("aa").isEmpty());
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

// The keyboard has its own model: it sees a layout turned on, and the next layout when its own is turned off
void ut_layoutsModel::keyboardFollowsSettings()
{
    KeyboardsLayoutModel settingsModel;
    KeyboardsLayoutModel keyboardModel;
    QSignalSpy enabledChanged(&keyboardModel, &KeyboardsLayoutModel::enabledKeyboardsChanged);
    QSignalSpy lastChanged(&keyboardModel, &KeyboardsLayoutModel::lastKeyboardLayoutChanged);

    settingsModel.setKeyboardLayoutEnabled("de", true);
    QTRY_VERIFY(enabledChanged.count() > 0);
    QCOMPARE(keyboardModel.enabledKeyboards(), QStringList({ "en", "de" }));

    settingsModel.setKeyboardLayoutEnabled("en", false);
    QTRY_COMPARE(keyboardModel.lastKeyboardLayout(), QString("de"));
    QVERIFY(lastChanged.count() > 0);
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

    // The digit row of the setting: ten keys of one digit each
    const QJsonArray digits = keyboard.value("digits").toArray();
    QCOMPARE(digits.size(), 10);
    for (const QJsonValue& digit : digits) {
        QVERIFY2(digit.toString().size() == 1 && digit.toString().at(0).isDigit(), qPrintable(digit.toString()));
    }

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
        for (int i = 0; i < accents.size(); i++) {
            const QString letter = keys.at(i).toString().chopped(2);
            const QString keyAccents = accents.at(i).toString();
            // The popup starts with the letter itself, then at least one other letter
            if (!keyAccents.isEmpty()) {
                QVERIFY2(keyAccents.startsWith(letter) && keyAccents.size() > letter.size(),
                    qPrintable(rowName + " key " + letter + ": " + keyAccents));
            }
        }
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

void ut_layoutsModel::longPressLetters_data()
{
    QTest::addColumn<QString>("code");
    QTest::addColumn<QString>("letters");

    // The letters a long press adds, sorted: only those of the language
    QTest::newRow("cs") << QString("cs") << QString("àáâãäèéêëìíîïòóôöùúûüýčďěňřšťůž");
    QTest::newRow("de") << QString("de") << QString("ßàáâãèéêëìíîïòóôùúû");
    QTest::newRow("en") << QString("en") << QString("àáâãäåçèéêëìíîïðñòóôöùúûüýþ");
    QTest::newRow("es") << QString("es") << QString("àáâãäåèéêëìíîïòóôöùúûü");
    QTest::newRow("fi") << QString("fi") << QString("àáâãèéêëìíîïòóôùúûü");
    QTest::newRow("fr") << QString("fr") << QString("àâæçèéêëîïôùûüÿœ");
    QTest::newRow("id") << QString("id") << QString("àáâãäèéêëìíîïòóôöùúûü");
    QTest::newRow("it") << QString("it") << QString("àáâäèéêëìíîïóôöùúûü");
    QTest::newRow("nl") << QString("nl") << QString("àáâãäèéêëìíîïòóôöùúûü");
    QTest::newRow("pl") << QString("pl") << QString("àáâãèéêëìíîïòóôöùúûüąćęńśźż");
    QTest::newRow("pt") << QString("pt") << QString("àáâãäèéêëìíîïòóôõöùúûü");
    QTest::newRow("ru") << QString("ru") << QString("ъё");
    QTest::newRow("sk") << QString("sk") << QString("áäéíóôúýčďĺľňŕšťž");
    QTest::newRow("sv") << QString("sv") << QString("àáâãèéêëìíîïòóôùúûü");
    QTest::newRow("tr") << QString("tr") << QString("iàáâãäçèéêëòóôöùúûü");
    QTest::newRow("uk") << QString("uk") << QString("їґ");
    QTest::newRow("vi") << QString("vi") << QString("àáâãèéêìíòóôõùúýăđĩũơưạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ");
}

void ut_layoutsModel::longPressLetters()
{
    QFETCH(QString, code);
    QFETCH(QString, letters);

    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    QJsonObject keyboard = keyboardModel->getKeyboardByCode(code);
    delete keyboardModel;

    QStringList keyLetters;
    QStringList accentLetters;
    for (int row = 1; row <= 3; row++) {
        const QString rowName = "row" + QString::number(row);
        for (const QJsonValue& key : keyboard.value(rowName).toArray()) {
            keyLetters << key.toString().chopped(2);
        }
        for (const QJsonValue& accents : keyboard.value("accents_" + rowName).toArray()) {
            // The first letter is the one of the key
            for (const QChar letter : accents.toString().mid(1)) {
                accentLetters << letter;
            }
        }
    }
    QStringList added;
    for (const QString& letter : accentLetters) {
        if (!keyLetters.contains(letter) && !added.contains(letter)) {
            added << letter;
        }
    }
    added.sort();
    QCOMPARE(added.join(""), letters);
}

static QStringList debugMessages;

static void collectDebugMessage(QtMsgType type, const QMessageLogContext& context, const QString& message)
{
    Q_UNUSED(context);
    if (type == QtDebugMsg) {
        debugMessages << message;
    }
}

// The settings list asks for every role of every row while it scrolls: no log line for each
void ut_layoutsModel::dataPrintsNothing()
{
    KeyboardsLayoutModel* keyboardModel = new KeyboardsLayoutModel(this);
    debugMessages.clear();
    QtMessageHandler testHandler = qInstallMessageHandler(collectDebugMessage);
    keyboardModel->data(keyboardModel->index(0), Qt::UserRole + 1);
    qInstallMessageHandler(testHandler);
    QCOMPARE(debugMessages, QStringList());
    delete keyboardModel;
}

void ut_layoutsModel::cleanup()
{
    MDConfItem enabledLayoutConfigItem("/tests/glacier/keyboard/enabledLayouts");
    MDConfItem lastKeyboardLayout("/tests/glacier/keyboard/lastKeyboard");
    MDConfItem digitRow("/tests/glacier/keyboard/digitRow");
    enabledLayoutConfigItem.unset();
    lastKeyboardLayout.unset();
    digitRow.unset();
    // Wait until dconf has written the values: the model reads them through its own client
    enabledLayoutConfigItem.sync();
    lastKeyboardLayout.sync();
    digitRow.sync();
}

QTEST_MAIN(ut_layoutsModel)
