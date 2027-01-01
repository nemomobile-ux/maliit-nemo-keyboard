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

#ifndef UT_LAYOUTSMODEL_H
#define UT_LAYOUTSMODEL_H

#include <QObject>

class ut_layoutsModel : public QObject {
    Q_OBJECT
private slots:
    void init();
    void enableKeyboardLayout();
    void enableKeepsRows();
    void enabledKeyboards();
    void digitRow();
    void lastLeyboardLayout();
    void keepLastLayout();
    void missingLayouts_data();
    void missingLayouts();
    void readFilesOnce();
    void brokenLayoutFile();
    void installedLayouts();
    void keyboardFollowsSettings();
    void layout_data();
    void layout();
    void longPressLetters_data();
    void longPressLetters();
    void dataPrintsNothing();
    void cleanup();
};

#endif // UT_LAYOUTSMODEL_H
