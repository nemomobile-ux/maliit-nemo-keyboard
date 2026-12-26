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

#ifndef KEYBOARDSLAYOUTMODEL_H
#define KEYBOARDSLAYOUTMODEL_H

#include <MDConfItem>
#include <QAbstractListModel>
#include <QJsonObject>
#include <QObject>

class KeyboardsLayoutModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(QStringList enabledKeyboards READ enabledKeyboards NOTIFY enabledKeyboardsChanged)
    Q_PROPERTY(QString lastKeyboardLayout READ lastKeyboardLayout WRITE setLastKeyboardLayout NOTIFY lastKeyboardLayoutChanged)
    Q_PROPERTY(int contentType READ contentType WRITE setContentType NOTIFY contentTypeChanged)
    // The digit row of the layout above the letters
    Q_PROPERTY(bool digitRow READ digitRow WRITE setDigitRow NOTIFY digitRowChanged)
    // The suggestion bar above the keys
    Q_PROPERTY(bool wordSuggestions READ wordSuggestions WRITE setWordSuggestions NOTIFY wordSuggestionsChanged)
    // Shift at the start of a sentence
    Q_PROPERTY(bool sentenceCapitals READ sentenceCapitals WRITE setSentenceCapitals NOTIFY sentenceCapitalsChanged)
    // Feedback of a pressed key
    Q_PROPERTY(bool keyVibration READ keyVibration WRITE setKeyVibration NOTIFY keyVibrationChanged)
    Q_PROPERTY(bool keySound READ keySound WRITE setKeySound NOTIFY keySoundChanged)

public:
    KeyboardsLayoutModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const;
    QVariant data(const QModelIndex& index, int role) const;
    QHash<int, QByteArray> roleNames() const { return m_hash; }

    Q_INVOKABLE bool isKeyboardLayoutEnabled(QString code) const;
    Q_INVOKABLE void setKeyboardLayoutEnabled(QString code, bool enabled);
    Q_INVOKABLE QJsonObject getKeyboardByCode(QString code);
    Q_INVOKABLE QString keyLabel(const QString& text) const;

    QStringList enabledKeyboards();

    QString lastKeyboardLayout();
    void setLastKeyboardLayout(QString code);

    bool digitRow() const;
    void setDigitRow(bool enabled);

    bool wordSuggestions() const;
    void setWordSuggestions(bool enabled);

    bool sentenceCapitals() const;
    void setSentenceCapitals(bool enabled);

    bool keyVibration() const;
    void setKeyVibration(bool enabled);

    bool keySound() const;
    void setKeySound(bool enabled);

    int contentType() { return m_contentType; }
    void setContentType(int type);
    QJsonObject getContentTypeLayout(const QJsonObject& file) const;

signals:
    void enabledKeyboardsChanged();
    void lastKeyboardLayoutChanged();
    void contentTypeChanged();
    void digitRowChanged();
    void wordSuggestionsChanged();
    void sentenceCapitalsChanged();
    void keyVibrationChanged();
    void keySoundChanged();

private:
    QHash<int, QByteArray> m_hash;
    // The layout files, parsed, sorted by file name
    QList<QJsonObject> m_layouts;
    QString m_configFilePath;
    int m_contentType;
    const QString m_layoutsDir;
    MDConfItem m_enabledLayoutConfigItem;
    MDConfItem m_lastKeyboardLayout;
    MDConfItem m_digitRow;
    MDConfItem m_wordSuggestions;
    MDConfItem m_sentenceCapitals;
    MDConfItem m_keyVibration;
    MDConfItem m_keySound;
    QJsonObject m_keyboardlayout;
};

#endif // KEYBOARDSLAYOUTMODEL_H
