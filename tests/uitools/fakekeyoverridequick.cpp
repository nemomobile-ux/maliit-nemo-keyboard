#include "fakekeyoverridequick.h"

FakeKeyOverrideQuick::FakeKeyOverrideQuick(QObject* parent)
    : QObject { parent }
{
}

QString FakeKeyOverrideQuick::label() const
{
    return m_label;
}

void FakeKeyOverrideQuick::setLabel(const QString& newLabel)
{
    if (m_label == newLabel)
        return;
    m_label = newLabel;
    emit labelChanged();
}

bool FakeKeyOverrideQuick::enabled() const
{
    return m_enabled;
}

void FakeKeyOverrideQuick::setEnabled(bool newEnabled)
{
    if (m_enabled == newEnabled)
        return;
    m_enabled = newEnabled;
    emit enabledChanged();
}

QString FakeKeyOverrideQuick::defaultLabel() const
{
    return m_defaultLabel;
}

void FakeKeyOverrideQuick::setDefaultLabel(const QString& newDefaultLabel)
{
    if (m_defaultLabel == newDefaultLabel)
        return;
    m_defaultLabel = newDefaultLabel;
    emit defaultLabelChanged();
}

QString FakeKeyOverrideQuick::defaultIcon() const
{
    return m_defaultIcon;
}

void FakeKeyOverrideQuick::setDefaultIcon(const QString& newDefaultIcon)
{
    if (m_defaultIcon == newDefaultIcon)
        return;
    m_defaultIcon = newDefaultIcon;
    emit defaultIconChanged();
}
