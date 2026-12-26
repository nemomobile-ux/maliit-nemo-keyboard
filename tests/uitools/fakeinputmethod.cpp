#include "fakeinputmethod.h"

FakeInputMethod::FakeInputMethod(QObject* parent)
    : QObject { parent }
    , m_appOrientation(0)
    , m_surroundingTextValid(true)
    , m_cursorPosition(0)
    , m_anchorPosition(0)
    , m_hasSelection(false)
    , m_contentType(0)
    , m_predictionEnabled(true)
    , m_autoCapitalizationEnabled(false)
    , m_hiddenText(false)
    , m_actionKeyOverride(QSharedPointer<FakeKeyOverrideQuick>(new FakeKeyOverrideQuick(this)))
{
}

int FakeInputMethod::screenWidth() const
{
    return 720;
}

int FakeInputMethod::screenHeight() const
{
    return 1080;
}

int FakeInputMethod::appOrientation() const
{
    return m_appOrientation;
}

void FakeInputMethod::setAppOrientation(int appOrientation)
{
    if (m_appOrientation == appOrientation) {
        return;
    }
    m_appOrientation = appOrientation;
    emit appOrientationChanged();
}

bool FakeInputMethod::isActive() const
{
    return true;
}

bool FakeInputMethod::surroundingTextValid() const
{
    return m_surroundingTextValid;
}

int FakeInputMethod::cursorPosition() const
{
    return m_cursorPosition;
}

int FakeInputMethod::anchorPosition() const
{
    return m_anchorPosition;
}

QString FakeInputMethod::surroundingText() const
{
    return m_surroundingText;
}

bool FakeInputMethod::hasSelection() const
{
    return m_hasSelection;
}

int FakeInputMethod::contentType() const
{
    return m_contentType;
}

void FakeInputMethod::setContentType(int contentType)
{
    if (m_contentType == contentType) {
        return;
    }
    m_contentType = contentType;
    emit contentTypeChanged();
}

bool FakeInputMethod::predictionEnabled() const
{
    return m_predictionEnabled;
}

void FakeInputMethod::setPredictionEnabled(bool enabled)
{
    if (m_predictionEnabled == enabled) {
        return;
    }
    m_predictionEnabled = enabled;
    emit predictionEnabledChanged();
}

bool FakeInputMethod::autoCapitalizationEnabled() const
{
    return m_autoCapitalizationEnabled;
}

void FakeInputMethod::setAutoCapitalizationEnabled(bool enabled)
{
    if (m_autoCapitalizationEnabled == enabled) {
        return;
    }
    m_autoCapitalizationEnabled = enabled;
    emit autoCapitalizationChanged();
}

bool FakeInputMethod::hiddenText() const
{
    return m_hiddenText;
}

FakeKeyOverrideQuick* FakeInputMethod::actionKeyOverride() const
{
    return m_actionKeyOverride.data();
}

void FakeInputMethod::inputMethodReset()
{
}

QString FakeInputMethod::lastCommit() const
{
    return m_lastCommit;
}

void FakeInputMethod::sendCommit(const QString& text, int replaceStart, int replaceLength, int cursorPos)
{
    Q_UNUSED(cursorPos)

    int start = qBound(0, m_cursorPosition + replaceStart, int(m_surroundingText.length()));
    int length = qBound(0, replaceLength, int(m_surroundingText.length()) - start);
    m_surroundingText.replace(start, length, text);
    m_cursorPosition = start + text.length();
    m_anchorPosition = m_cursorPosition;
    m_lastCommit = text;
    emit lastCommitChanged();
    emit surroundingTextChanged();
    emit cursorPositionChanged();
}

void FakeInputMethod::sendKey(int key, int modifiers, const QString& text, int type)
{
    Q_UNUSED(modifiers)
    Q_UNUSED(text)
    Q_UNUSED(type)

    if (key == Qt::Key_Backspace && m_cursorPosition > 0) {
        m_surroundingText.remove(m_cursorPosition - 1, 1);
        m_cursorPosition--;
        emit surroundingTextChanged();
    } else if (key == Qt::Key_Left && m_cursorPosition > 0) {
        m_cursorPosition--;
    } else if (key == Qt::Key_Right && m_cursorPosition < m_surroundingText.length()) {
        m_cursorPosition++;
    } else {
        return;
    }
    m_anchorPosition = m_cursorPosition;
    emit cursorPositionChanged();
}

void FakeInputMethod::clearText()
{
    m_surroundingText.clear();
    m_cursorPosition = 0;
    m_anchorPosition = 0;
    m_lastCommit.clear();
    emit lastCommitChanged();
    emit surroundingTextChanged();
    emit cursorPositionChanged();
}

void FakeInputMethod::activateActionKey()
{
    sendCommit(QStringLiteral("\n"));
}

QRectF FakeInputMethod::inputMethodArea() const
{
    return m_inputMethodArea;
}

void FakeInputMethod::setInputMethodArea(const QRectF& area)
{
    if (m_inputMethodArea == area) {
        return;
    }
    m_inputMethodArea = area;
    emit inputMethodAreaChanged();
}

void FakeInputMethod::setScreenRegion(const QRectF& region)
{
    Q_UNUSED(region)
}
