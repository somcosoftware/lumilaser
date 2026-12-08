#include "systeminfo.h"

#include <QFile>
#include <QQuickWindow>
#include <QTimer>

namespace {
constexpr std::chrono::milliseconds k_timerInterval{500};
}

SystemInfo::SystemInfo(QObject *parent)
    : QObject{parent}
{
    m_timer = new QTimer{this};
    connect(m_timer, &QTimer::timeout, this, &SystemInfo::readAll);
    readAll();
    m_timer->start(k_timerInterval);
}

void SystemInfo::readAll()
{
    readCpuLoad();
    readGpuLoad();
    readCpuTemperature();
}

void SystemInfo::readCpuLoad()
{
    QFile file(QStringLiteral("/proc/stat"));

    setPercent(-1);
    if (!file.open(QFile::ReadOnly)) {
        if (!m_fileDebugPrintDone2) {
            qDebug() << "Cannot open /proc/stat file (CPU info)";
            m_fileDebugPrintDone2 = true;
        }
        return;
    }
    const auto times = file.readLine().simplified().split(' ').mid(1);
    const int idleTime = times.at(3).toInt();
    int totalTime = 0;
    for (const auto &time : times)
        totalTime += time.toInt();
    setPercent(100.0 * (1 - double(idleTime - m_prevIdleTime) / double(totalTime - m_prevTotalTime)));
    m_prevIdleTime = idleTime;
    m_prevTotalTime = totalTime;
    QMutexLocker lock(&m_mutex);
    setFps(m_frames * 2);
    m_frames = 0;
}

void SystemInfo::readGpuLoad()
{
    QFile fileGpu(QStringLiteral("/sys/kernel/debug/gc/idle"));

    setGpuPercent(-1);
    if (!fileGpu.open(QFile::ReadOnly)) {
        if (!m_fileDebugPrintDone) {
            qDebug() << "\nCannot open /sys/kernel/debug/gc/idle file (GPU info). Must be root!\n";
            m_fileDebugPrintDone = true;
        }
        return;
    }
    QByteArray fileData = fileGpu.readAll();
    QString text(fileData);
    text.replace(QString(","), QString(""));
    const auto times = text.simplified().split(' ').mid(0);

    const auto onTime = times.at(1).toDouble();
    const auto offTime = times.at(4).toDouble();
    const auto idleTime = times.at(7).toDouble();
    const auto suspendTime = times.at(10).toDouble();

    setGpuPercent(100.0 * (double(onTime - m_prevGpuOnTime) / double(onTime + offTime + idleTime + suspendTime
                                                               - m_prevGpuOnTime - m_prevGpuOffTime - m_prevGpuIdleTime - m_prevGpuSuspendTime)));

    m_prevGpuOnTime = onTime;
    m_prevGpuOffTime = offTime;
    m_prevGpuIdleTime = idleTime;
    m_prevGpuSuspendTime = suspendTime;
}

void SystemInfo::readCpuTemperature()
{
    QFile file(QStringLiteral("/sys/devices/virtual/thermal/thermal_zone0/temp"));

    if (!file.open(QFile::ReadOnly)) {
        if (!m_fileDebugPrintDone) {
            qDebug() << "\nCannot open /sys/devices/virtual/thermal/thermal_zone0/temp file (CPU temp info). Must be root!\n";
            m_fileDebugPrintDone = true;
        }
        setCpuTemp(-1);
        return;
    }
    QString fileData = file.readAll();
    setCpuTemp(fileData.toInt());
}

void SystemInfo::componentComplete()
{
    QObject *p = parent();
    while (p) {
        if (auto w = qobject_cast<QQuickWindow *>(p)) {
            connect(w, &QQuickWindow::frameSwapped, this, [this]{
                    QMutexLocker lock(&m_mutex);
                    ++m_frames;
                }, Qt::DirectConnection);
            break;
        }
        p = p->parent();
    }
}

double SystemInfo::percent() const
{
    return m_percent;
}

void SystemInfo::setPercent(double newPercent)
{
    newPercent = qRound(newPercent * 100 / 100.00) ;
    m_percent = newPercent;
    emit percentChanged();
}

void SystemInfo::setFps(double newFps)
{
    if (qFuzzyCompare(m_fps, newFps))
        return;
    m_fps = newFps;
    emit fpsChanged();
}

double SystemInfo::gpuPercent() const
{
    return m_gpuPercent;
}

double SystemInfo::cpuTemp() const
{
    return m_cpuTemp / 1000.0;
}

bool SystemInfo::enabled() const
{
    return m_timer->isActive();
}

void SystemInfo::setEnabled(bool enabled)
{
    if (enabled == m_timer->isActive())
        return;

    if (enabled) {
        m_timer->start(k_timerInterval);
    } else {
        m_timer->stop();
        setPercent(0);
        setFps(0);
        setGpuPercent(0);
        setCpuTemp(0);
    }
    emit enabledChanged();
}

void SystemInfo::setGpuPercent(double newPercent)
{
    m_gpuPercent = qRound(newPercent);
    emit gpuPercentChanged();
}

void SystemInfo::setCpuTemp(int newTemp)
{
    if (m_cpuTemp != newTemp) {
        m_cpuTemp = newTemp;
        emit cpuTempChanged();
    }
}
