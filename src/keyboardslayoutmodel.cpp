/*
 * Copyright (C) 2022-2025 Chupligin Sergey <neochapay@gmail.com>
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

#include "keyboardslayoutmodel.h"
#include "qjsondocument.h"

#include <QDebug>
#include <QDirIterator>
#include <QJsonDocument>
#include <QJsonObject>

KeyboardsLayoutModel::KeyboardsLayoutModel(QObject* parent)
#ifdef UNIT_TEST
    : m_enabledLayoutConfigItem("/tests/glacier/keyboard/enabledLayouts")
    , m_lastKeyboardLayout("/tests/glacier/keyboard/lastKeyboard")
    , m_digitRow("/tests/glacier/keyboard/digitRow")
    , m_wordSuggestions("/tests/glacier/keyboard/wordSuggestions")
    , m_sentenceCapitals("/tests/glacier/keyboard/sentenceCapitals")
    , m_keyVibration("/tests/glacier/keyboard/keyVibration")
    , m_keySound("/tests/glacier/keyboard/keySound")
    , m_contentType(0)
    , m_layoutsDir(qEnvironmentVariable("KEYBOARD_PREFIX_PATH") + "/usr/share/glacier-keyboard/layouts")
#else
    : m_enabledLayoutConfigItem("/home/glacier/keyboard/enabledLayouts")
    , m_lastKeyboardLayout("/home/glacier/keyboard/lastKeyboard")
    , m_digitRow("/home/glacier/keyboard/digitRow")
    , m_wordSuggestions("/home/glacier/keyboard/wordSuggestions")
    , m_sentenceCapitals("/home/glacier/keyboard/sentenceCapitals")
    , m_keyVibration("/home/glacier/keyboard/keyVibration")
    , m_keySound("/home/glacier/keyboard/keySound")
    , m_contentType(0)
    , m_layoutsDir(qEnvironmentVariable("KEYBOARD_PREFIX_PATH") + "/usr/share/glacier-keyboard/layouts")
#endif
{
    QStringList layoutsFiles;
    QDirIterator it(m_layoutsDir, QStringList() << "*.json", QDir::Files);
    while (it.hasNext()) {
        layoutsFiles << it.next();
    }
    // The directory lists the files in no fixed order; the settings list the layouts by code
    layoutsFiles.sort();
    // Each file is read once: the settings list asks for several roles of every row while it scrolls
    for (const QString& fileName : layoutsFiles) {
        QFile file(fileName);
        if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
            qWarning() << "Cannot read the keyboard layout" << fileName;
            continue;
        }
        QJsonParseError error;
        const QJsonDocument document = QJsonDocument::fromJson(file.readAll(), &error);
        if (error.error != QJsonParseError::NoError || !document.isObject()) {
            qWarning() << "The keyboard layout" << fileName << "is not a JSON object:" << error.errorString();
            continue;
        }
        m_layouts << document.object();
    }

    m_hash.insert(Qt::UserRole, QByteArray("code"));
    m_hash.insert(Qt::UserRole + 1, QByteArray("name"));
    m_hash.insert(Qt::UserRole + 2, QByteArray("local_name"));
    m_hash.insert(Qt::UserRole + 3, QByteArray("row1"));
    m_hash.insert(Qt::UserRole + 4, QByteArray("row2"));
    m_hash.insert(Qt::UserRole + 5, QByteArray("row3"));
    m_hash.insert(Qt::UserRole + 6, QByteArray("accents_row1"));
    m_hash.insert(Qt::UserRole + 7, QByteArray("accents_row2"));
    m_hash.insert(Qt::UserRole + 8, QByteArray("accents_row3"));
    m_hash.insert(Qt::UserRole + 9, QByteArray("is_enabled"));

    // A changed list must not reset the model: the settings list would jump to the top
    connect(&m_enabledLayoutConfigItem, &MDConfItem::valueChanged, this, [this]() {
        if (rowCount() > 0) {
            emit dataChanged(index(0), index(rowCount() - 1), { Qt::UserRole + 9 });
        }
    });

    if (!m_enabledLayoutConfigItem.value().isValid()) {
        m_enabledLayoutConfigItem.set("en");
        m_enabledLayoutConfigItem.sync();
    }
    // The keyboard runs in maliit-server: it learns the choice of the settings from dconf
    connect(&m_enabledLayoutConfigItem, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::enabledKeyboardsChanged);
    connect(&m_lastKeyboardLayout, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::lastKeyboardLayoutChanged);
    // The last layout falls back to an enabled one
    connect(&m_enabledLayoutConfigItem, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::lastKeyboardLayoutChanged);

    if (!m_lastKeyboardLayout.value().isValid() || m_lastKeyboardLayout.value().toString().isEmpty()) {
        m_lastKeyboardLayout.set("en");
        m_lastKeyboardLayout.sync();
    }

    connect(&m_digitRow, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::digitRowChanged);
    connect(&m_wordSuggestions, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::wordSuggestionsChanged);
    connect(&m_sentenceCapitals, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::sentenceCapitalsChanged);
    connect(&m_keyVibration, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::keyVibrationChanged);
    connect(&m_keySound, &MDConfItem::valueChanged, this, &KeyboardsLayoutModel::keySoundChanged);
}

int KeyboardsLayoutModel::rowCount(const QModelIndex& parent) const
{
    return m_layouts.size();
}

QVariant KeyboardsLayoutModel::data(const QModelIndex& index, int role) const
{
    Q_UNUSED(role);
    if (!index.isValid() || index.row() >= m_layouts.size()) {
        return QVariant();
    }

    const QJsonObject file = m_layouts.at(index.row());
    const QJsonObject layout = getContentTypeLayout(file);

    if (role == Qt::UserRole) {
        return file.value("code").toString();
    } else if (role == Qt::UserRole + 1) {
        return file.value("name").toString();
    } else if (role == Qt::UserRole + 2) {
        return file.value("local_name").toString();
    } else if (role == Qt::UserRole + 3) {
        return layout.value("row1").toString();
    } else if (role == Qt::UserRole + 4) {
        return layout.value("row2").toString();
    } else if (role == Qt::UserRole + 5) {
        return layout.value("row3").toString();
    } else if (role == Qt::UserRole + 6) {
        return layout.value("accents_row1").toString();
    } else if (role == Qt::UserRole + 7) {
        return layout.value("accents_row2").toString();
    } else if (role == Qt::UserRole + 8) {
        return layout.value("accents_row3").toString();
    } else if (role == Qt::UserRole + 9) {
        return this->isKeyboardLayoutEnabled(layout.value("code").toString());
    }

    return QVariant();
}

bool KeyboardsLayoutModel::isKeyboardLayoutEnabled(QString code) const
{
    return m_enabledLayoutConfigItem.value().toString().split(";").contains(code);
}

void KeyboardsLayoutModel::setKeyboardLayoutEnabled(QString code, bool enabled)
{
    // The keyboard needs a layout: the last one stays on
    if (!enabled && enabledKeyboards() == QStringList({ code })) {
        qWarning() << "The last keyboard layout" << code << "stays on";
        return;
    }
    if (isKeyboardLayoutEnabled(code) != enabled) {
        QStringList enabledLayouts = m_enabledLayoutConfigItem.value().toString().split(";", Qt::SkipEmptyParts);
        if (enabled) {
            enabledLayouts.push_back(code);
        } else {
            enabledLayouts.removeAt(enabledLayouts.lastIndexOf(code));
        }
        m_enabledLayoutConfigItem.set(enabledLayouts.join(";"));
        if (lastKeyboardLayout() == code) {
            setLastKeyboardLayout(enabledLayouts.last());
        }
        emit enabledKeyboardsChanged();
    }
}

// Only layouts that exist: an empty list or a removed layout would leave the keyboard without keys
QStringList KeyboardsLayoutModel::enabledKeyboards()
{
    QStringList layouts;
    const QStringList codes = m_enabledLayoutConfigItem.value().toString().split(";", Qt::SkipEmptyParts);
    // In the order of the user
    for (const QString& code : codes) {
        for (const QJsonObject& file : std::as_const(m_layouts)) {
            if (file.value("code").toString() == code) {
                layouts << code;
                break;
            }
        }
    }
    if (layouts.isEmpty()) {
        layouts << QStringLiteral("en");
    }
    return layouts;
}

// A combining mark alone (a Thai vowel sign) draws nothing: show it on a dotted circle
QString KeyboardsLayoutModel::keyLabel(const QString& text) const
{
    if (!text.isEmpty() && text.at(0).category() == QChar::Mark_NonSpacing) {
        return QStringLiteral("\u25CC") + text;
    }
    return text;
}

QString KeyboardsLayoutModel::lastKeyboardLayout()
{
    const QStringList layouts = enabledKeyboards();
    const QString code = m_lastKeyboardLayout.value().toString();
    if (!layouts.contains(code)) {
        return layouts.first();
    }
    return code;
}

void KeyboardsLayoutModel::setLastKeyboardLayout(QString code)
{
    if (isKeyboardLayoutEnabled(code) && !code.isEmpty()) {
        m_lastKeyboardLayout.set(code);
        m_lastKeyboardLayout.sync();
        emit lastKeyboardLayoutChanged();
    }
}

void KeyboardsLayoutModel::setContentType(int type)
{
    if (m_contentType == type) {
        return;
    }

    m_contentType = type;
    beginResetModel();
    emit contentTypeChanged();
    endResetModel();
}

QJsonObject KeyboardsLayoutModel::getContentTypeLayout(const QJsonObject& file) const
{
    QString layoutObject = "base";
    if (m_contentType == 3) {
        layoutObject = "email";
    }

    if (m_contentType == 4) {
        layoutObject = "url";
    }

    QJsonObject keyboardlayout = file.value(layoutObject).toObject();
    if (keyboardlayout.isEmpty()) {
        qWarning() << "layout" << layoutObject << "is empty. Use base layout";
        keyboardlayout = file.value("base").toObject();
    }
    keyboardlayout.insert("code", file.value("code"));
    keyboardlayout.insert("name", file.value("name"));
    keyboardlayout.insert("local_name", file.value("local_name"));

    return keyboardlayout;
}

QJsonObject KeyboardsLayoutModel::getKeyboardByCode(QString code)
{
    for (const QJsonObject& file : std::as_const(m_layouts)) {
        if (file.value("code").toString() == code) {
            return getContentTypeLayout(file);
        }
    }

    return QJsonObject();
}

bool KeyboardsLayoutModel::digitRow() const
{
    return m_digitRow.value(false).toBool();
}

void KeyboardsLayoutModel::setDigitRow(bool enabled)
{
    if (enabled == digitRow()) {
        return;
    }
    m_digitRow.set(enabled);
    m_digitRow.sync();
    emit digitRowChanged();
}

bool KeyboardsLayoutModel::wordSuggestions() const
{
    return m_wordSuggestions.value(true).toBool();
}

void KeyboardsLayoutModel::setWordSuggestions(bool enabled)
{
    if (enabled == wordSuggestions()) {
        return;
    }
    m_wordSuggestions.set(enabled);
    m_wordSuggestions.sync();
    emit wordSuggestionsChanged();
}

bool KeyboardsLayoutModel::sentenceCapitals() const
{
    return m_sentenceCapitals.value(true).toBool();
}

void KeyboardsLayoutModel::setSentenceCapitals(bool enabled)
{
    if (enabled == sentenceCapitals()) {
        return;
    }
    m_sentenceCapitals.set(enabled);
    m_sentenceCapitals.sync();
    emit sentenceCapitalsChanged();
}

bool KeyboardsLayoutModel::keyVibration() const
{
    return m_keyVibration.value(true).toBool();
}

void KeyboardsLayoutModel::setKeyVibration(bool enabled)
{
    if (enabled == keyVibration()) {
        return;
    }
    m_keyVibration.set(enabled);
    m_keyVibration.sync();
    emit keyVibrationChanged();
}

bool KeyboardsLayoutModel::keySound() const
{
    return m_keySound.value(false).toBool();
}

void KeyboardsLayoutModel::setKeySound(bool enabled)
{
    if (enabled == keySound()) {
        return;
    }
    m_keySound.set(enabled);
    m_keySound.sync();
    emit keySoundChanged();
}
