#ifndef FAKEINPUTMETHOD_H
#define FAKEINPUTMETHOD_H

#include <QObject>
#include <QRectF>
#include <QSharedPointer>

#include "fakekeyoverridequick.h"

class FakeInputMethod : public QObject {
    Q_OBJECT
    Q_PROPERTY(int screenWidth READ screenWidth NOTIFY screenWidthChanged)
    Q_PROPERTY(int screenHeight READ screenHeight NOTIFY screenHeightChanged)
    Q_PROPERTY(int appOrientation READ appOrientation WRITE setAppOrientation NOTIFY appOrientationChanged)
    Q_PROPERTY(FakeKeyOverrideQuick* actionKeyOverride READ actionKeyOverride NOTIFY actionKeyOverrideChanged)
    Q_PROPERTY(bool active READ isActive NOTIFY activeChanged)
    Q_PROPERTY(bool surroundingTextValid READ surroundingTextValid NOTIFY surroundingTextValidChanged)
    Q_PROPERTY(QString surroundingText READ surroundingText NOTIFY surroundingTextChanged)
    Q_PROPERTY(int cursorPosition READ cursorPosition NOTIFY cursorPositionChanged)
    Q_PROPERTY(int anchorPosition READ anchorPosition NOTIFY anchorPositionChanged)
    Q_PROPERTY(bool hasSelection READ hasSelection NOTIFY hasSelectionChanged)
    Q_PROPERTY(int contentType READ contentType WRITE setContentType NOTIFY contentTypeChanged)
    Q_PROPERTY(bool predictionEnabled READ predictionEnabled NOTIFY predictionEnabledChanged)
    Q_PROPERTY(bool autoCapitalizationEnabled READ autoCapitalizationEnabled NOTIFY autoCapitalizationChanged)
    Q_PROPERTY(bool hiddenText READ hiddenText NOTIFY hiddenTextChanged)
    Q_PROPERTY(QString lastCommit READ lastCommit NOTIFY lastCommitChanged)
    // The area that the keyboard gave the application
    Q_PROPERTY(QRectF inputMethodArea READ inputMethodArea NOTIFY inputMethodAreaChanged)
public:
    explicit FakeInputMethod(QObject* parent = nullptr);

    int screenWidth() const;
    int screenHeight() const;
    int appOrientation() const;
    // The tests turn the application as maliit-server reports it: 0, 90, 180 or 270
    void setAppOrientation(int appOrientation);
    bool isActive() const;
    bool surroundingTextValid() const;
    int cursorPosition() const;
    int anchorPosition() const;
    QString surroundingText() const;
    bool hasSelection() const;
    int contentType() const;
    // The test steps set the content type a text field would have
    void setContentType(int contentType);
    bool predictionEnabled() const;
    bool autoCapitalizationEnabled() const;
    bool hiddenText() const;
    FakeKeyOverrideQuick* actionKeyOverride() const;
    QString lastCommit() const;
    QRectF inputMethodArea() const;

    // What the keyboard sends: edits surroundingText and cursorPosition like a text field
    Q_INVOKABLE void sendCommit(const QString& text, int replaceStart = 0, int replaceLength = 0, int cursorPos = -1);
    Q_INVOKABLE void sendKey(int key, int modifiers = 0, const QString& text = QString(), int type = 2);
    Q_INVOKABLE void activateActionKey();
    Q_INVOKABLE void setInputMethodArea(const QRectF& area);
    Q_INVOKABLE void setScreenRegion(const QRectF& region);
    // The test steps turn prediction off as a text field with Qt.ImhNoPredictiveText does
    Q_INVOKABLE void setPredictionEnabled(bool enabled);
    // A text field without Qt.ImhNoAutoUppercase
    Q_INVOKABLE void setAutoCapitalizationEnabled(bool enabled);
    // Empties the text field between test cases
    Q_INVOKABLE void clearText();

signals:
    void screenWidthChanged();
    void screenHeightChanged();
    void appOrientationChanged();
    void activeChanged();
    void surroundingTextValidChanged();
    void cursorPositionChanged();
    void anchorPositionChanged();
    void surroundingTextChanged();
    void hasSelectionChanged();
    void contentTypeChanged();
    void predictionEnabledChanged();
    void autoCapitalizationChanged();
    void hiddenTextChanged();
    void actionKeyOverrideChanged();
    void lastCommitChanged();
    void inputMethodAreaChanged();

public slots:
    void inputMethodReset();

private:
    int m_screenWidth;
    int m_screenHeight;
    int m_appOrientation;
    bool m_active;
    bool m_surroundingTextValid;
    int m_cursorPosition;
    int m_anchorPosition;
    QString m_surroundingText;
    bool m_hasSelection;
    int m_contentType;
    bool m_predictionEnabled;
    bool m_autoCapitalizationEnabled;
    bool m_hiddenText;
    QString m_lastCommit;
    QRectF m_inputMethodArea;
    QSharedPointer<FakeKeyOverrideQuick> m_actionKeyOverride;
    //    KeyOverrideQuick *m_actionKeyOverride = nullptr;
};

#endif // FAKEINPUTMETHOD_H
