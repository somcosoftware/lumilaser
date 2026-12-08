#include "HumanViewController.h"

HumanViewController::HumanViewController()
    : QObject(nullptr)
{}

bool HumanViewController::modelRotationEnabled() const
{
    return m_modelRotationEnabled;
}

void HumanViewController::setModelRotationEnabled(bool newModelRotationEnabled)
{
    if (m_modelRotationEnabled == newModelRotationEnabled)
        return;
    m_modelRotationEnabled = newModelRotationEnabled;
    emit modelRotationEnabledChanged();
}
