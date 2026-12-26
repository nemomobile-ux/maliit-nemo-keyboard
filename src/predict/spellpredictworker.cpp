/*
 * Copyright (C) 2014 Canonical, Ltd.
 *
 * Redistribution and use in source and binary forms, with or without modification,
 * are permitted provided that the following conditions are met:
 *
 * Redistributions of source code must retain the above copyright notice, this list
 * of conditions and the following disclaimer.
 * Redistributions in binary form must reproduce the above copyright notice, this list
 * of conditions and the following disclaimer in the documentation and/or other materials
 * provided with the distribution.
 * Neither the name of Nokia Corporation nor the names of its contributors may be
 * used to endorse or promote products derived from this software without specific
 * prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY
 * EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
 * MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL
 * THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 * EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
 * HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
 * OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
 * SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 *
 */

#include "spellpredictworker.h"

#include <QDebug>
#include <QFile>

SpellPredictWorker::SpellPredictWorker(QObject* parent)
    : QObject(parent)
    , m_candidatesContext()
    , m_presageCandidates(CandidatesCallback(m_candidatesContext))
    , m_presage(&m_presageCandidates,
          (qEnvironmentVariable("KEYBOARD_PREFIX_PATH") + "/usr/share/glacier-keyboard/presage.xml").toStdString())
    , m_presageDatabase(false)
    , m_spellChecker()
    , m_limit(5)
{
    try {
        m_presage.config("Presage.Selector.SUGGESTIONS", "6");
        m_presage.config("Presage.Selector.REPEAT_SUGGESTIONS", "yes");
    } catch (const PresageException& error) {
        qWarning() << "presage could not be set up:" << error.what();
    }
}

void SpellPredictWorker::parsePredictionText(const QString& surroundingLeft, const QString& origPreedit)
{
    m_candidatesContext = (surroundingLeft.toStdString() + origPreedit.toStdString());

    QStringList list;

    QString preedit = origPreedit;

    // Allow plugins to override certain words such as ('i' -> 'I')
    if (m_overrides.contains(preedit.toLower())) {
        preedit = m_overrides[preedit.toLower()];
        list << preedit;
        // Emit the override corrections instantly so they're always up-to-date
        // as they're often used for short words like 'I'
        Q_EMIT newPredictionSuggestions(origPreedit, list);
    } else if (m_spellChecker.spell(preedit)) {
        // If the user input is spelt correctly add it to the start of the predictions
        list << preedit;
    }

    if (!m_presageDatabase) {
        Q_EMIT newPredictionSuggestions(origPreedit, list);
        return;
    }

    try {
        const std::vector<std::string> predictions = m_presage.predict();

        std::vector<std::string>::const_iterator it;
        for (it = predictions.begin(); it != predictions.end(); ++it) {
            QString prediction = QString::fromStdString(*it);
            // Presage will implicitly learn any words the user types as part
            // of its prediction model, so we only provide predictions for
            // words that have been explicitly added to the spellcheck dictionary.
            QString predictionTitleCase = prediction;
            predictionTitleCase[0] = prediction.at(0).toUpper();
            if (m_spellChecker.spell(prediction) || m_spellChecker.spell(predictionTitleCase) || m_spellChecker.spell(prediction.toUpper())) {
                list << prediction;
            }
        }

    } catch (const PresageException& error) {
        // A broken or locked database: the spell checker goes on alone
        qWarning() << "presage failed, word prediction is off for this language:" << error.what();
        m_presageDatabase = false;
    }

    Q_EMIT newPredictionSuggestions(origPreedit, list);
}

void SpellPredictWorker::setLanguage(QString locale)
{
    QString dbFileName = "database_" + locale + ".db";
    QString fullPath(qEnvironmentVariable("KEYBOARD_PREFIX_PATH") + "/usr/share/presage/" + dbFileName);
    m_spellChecker.setLanguage(locale);
    m_spellChecker.setEnabled(true);

    m_presageDatabase = QFile::exists(fullPath);
    if (!m_presageDatabase) {
        qWarning() << "No presage database" << fullPath << "- only the spell checker suggests words";
        return;
    }

    try {
        m_presage.config("Presage.Predictors.DefaultSmoothedNgramPredictor.DBFILENAME", fullPath.toLatin1().data());
    } catch (const PresageException& error) {
        qWarning() << "presage cannot use" << fullPath << "- only the spell checker suggests words:" << error.what();
        m_presageDatabase = false;
    }
}

void SpellPredictWorker::suggest(const QString& word, int limit)
{
    QStringList suggestions;
    // The words that start with the typed part, from presage: "wor" gives "world", "work"
    if (m_presageDatabase && !word.isEmpty()) {
        m_candidatesContext = word.toStdString();
        try {
            const std::vector<std::string> predictions = m_presage.predict();
            for (const std::string& prediction : predictions) {
                QString completion = QString::fromStdString(prediction);
                if (suggestions.size() >= limit || completion.length() <= word.length()
                    || !completion.startsWith(word, Qt::CaseInsensitive)) {
                    continue;
                }
                // A capital at the start stays: "Wor" gives "World"
                if (word.at(0).isUpper()) {
                    completion[0] = completion.at(0).toUpper();
                }
                // Presage learns every typed word; suggest only the words of the dictionary
                if (m_spellChecker.spell(completion)) {
                    suggestions << completion;
                }
            }
        } catch (const PresageException& error) {
            // A broken or locked database: the spell checker goes on alone
            qWarning() << "presage failed, word completion is off for this language:" << error.what();
            m_presageDatabase = false;
        }
    }
    // Then the corrections of a misspelled word
    if (!m_spellChecker.spell(word)) {
        const QStringList corrections = m_spellChecker.suggest(word, limit);
        for (const QString& correction : corrections) {
            if (suggestions.size() < limit && !suggestions.contains(correction)) {
                suggestions << correction;
            }
        }
    }
    // If spelt correctly still send empty suggestions so the plugin knows we
    // have finished processing.
    Q_EMIT newSpellingSuggestions(word, suggestions);
}

void SpellPredictWorker::newSpellCheckWord(QString word)
{
    suggest(word, m_limit);
}

void SpellPredictWorker::addToUserWordList(const QString& word)
{
    m_spellChecker.addToUserWordList(word);
}

void SpellPredictWorker::setSpellCheckLimit(int limit)
{
    m_limit = limit;
}

void SpellPredictWorker::addOverride(const QString& orig, const QString& overriden)
{
    m_overrides[orig] = overriden;
}
