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
