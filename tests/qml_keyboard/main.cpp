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

#include <QQmlContext>
#include <QQmlEngine>
#include <QtQuickTest>

#include "../uitools/fakeinputmethod.h"
#include "../uitools/maliitquick.h"

// Gives the test cases what the Maliit server gives the keyboard: the Maliit enums and MInputMethodQuick, here a fake
// that records the commits
class Setup : public QObject {
    Q_OBJECT

public slots:
    void qmlEngineAvailable(QQmlEngine* engine)
    {
        qmlRegisterUncreatableType<MaliitQuick>("com.meego.maliitquick", 1, 0, "Maliit", "Maliit enums only");
        engine->rootContext()->setContextProperty("MInputMethodQuick", new FakeInputMethod(engine));
    }
};

QUICK_TEST_MAIN_WITH_SETUP(keyboard, Setup)

#include "main.moc"
