#include "WindowManager.h"

#include <QDebug>
#include <QFile>


WindowManager::WindowManager():
    QObject(nullptr)
{}

double WindowManager::baseItemSize() const {
    // Figma: 65 px
    return 65;
}

double WindowManager::baseMarginsSize() const {
    // Figma: 20 px
    return 20;
}

double WindowManager::fontSize() const {
    return 22;
}

double WindowManager::fontSizeVeryBig() const {
    return 32;
}

QString WindowManager::modelSource() const {
    // The model is built in only when MasterModule/assets/model/Male0_05.glb exists.
    static const QString source = [] {
        if (QFile::exists(QStringLiteral(":/model/Male0_05.glb")))
            return QStringLiteral("qrc:/model/Male0_05.glb");

        qWarning() << "3D model not built in (MasterModule/assets/model/Male0_05.glb missing); "
                      "the 3D view stays empty.";
        return QString();
    }();
    return source;
}

bool WindowManager::fullScreenMode() const
{
    return m_fullScreenMode;
}

void WindowManager::setFullScreenMode(bool newFullScreenMode)
{
    if (m_fullScreenMode == newFullScreenMode)
        return;
    m_fullScreenMode = newFullScreenMode;
    emit fullScreenModeChanged();
}

bool WindowManager::showSystemInfo() const
{
    return m_showSystemInfo;
}

void WindowManager::setShowSystemInfo(bool newShowSystemInfo)
{
    if (m_showSystemInfo == newShowSystemInfo)
        return;
    m_showSystemInfo = newShowSystemInfo;
    emit showSystemInfoChanged();
}
