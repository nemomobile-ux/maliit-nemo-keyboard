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

#include <QtTest/QtTest>
#include <src/predictormodel.h>

class ut_predictorModel : public QObject {
    Q_OBJECT
private slots:
    void invalidIndex();
    void threadOwner();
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

QTEST_MAIN(ut_predictorModel)

#include "ut_predictorModel.moc"
