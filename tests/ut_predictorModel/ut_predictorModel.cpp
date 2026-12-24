/*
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

#include <QTemporaryDir>
#include <QtTest/QtTest>
#include <src/predictormodel.h>

class ut_predictorModel : public QObject {
    Q_OBJECT
private slots:
    void invalidIndex();
    void threadOwner();
    void brokenDatabase();
};

// A view may ask for an index that is not in the model: it gets no value, and no word outside the list
void ut_predictorModel::invalidIndex()
{
    PredictorModel model;
    model.reload({ "world", "work" });
    QCOMPARE(model.rowCount(QModelIndex()), 2);
    QCOMPARE(model.data(model.index(1), Qt::UserRole + 1).toString(), QString("work"));
    QVERIFY(!model.data(QModelIndex(), Qt::UserRole).isValid());
    QVERIFY(!model.data(QModelIndex(), Qt::UserRole + 1).isValid());
}

// The model owns the thread of the spell checker: it goes with the model, with the worker in it
void ut_predictorModel::threadOwner()
{
    PredictorModel* model = new PredictorModel();
    QPointer<QThread> thread = model->findChild<QThread*>();
    QVERIFY(thread);
    QVERIFY(thread->isRunning());
    delete model;
    QVERIFY(thread.isNull());
}

// presage throws when its database is broken; the spell checker goes on alone, the keyboard does not abort
void ut_predictorModel::brokenDatabase()
{
    QTemporaryDir prefix;
    QVERIFY(QDir().mkpath(prefix.path() + "/usr/share/presage"));
    QVERIFY(QFile::link("/usr/share/hunspell", prefix.path() + "/usr/share/hunspell"));
    QFile database(prefix.path() + "/usr/share/presage/database_en.db");
    QVERIFY(database.open(QIODevice::WriteOnly));
    database.write("not an SQLite database, but a text of more than one hundred bytes, which SQLite reads as a header..");
    database.close();

    const QByteArray systemPrefix = qgetenv("KEYBOARD_PREFIX_PATH");
    qputenv("KEYBOARD_PREFIX_PATH", prefix.path().toUtf8());
    PredictorModel model;
    model.setLanguage("en");
    model.check("helo");
    QTRY_VERIFY(model.rowCount(QModelIndex()) > 0);
    model.check("wor");
    QTRY_VERIFY(model.data(model.index(0), Qt::UserRole + 1).toString() != "hello");
    QVERIFY(model.rowCount(QModelIndex()) > 0);
    qputenv("KEYBOARD_PREFIX_PATH", systemPrefix);
}

QTEST_MAIN(ut_predictorModel)

#include "ut_predictorModel.moc"
