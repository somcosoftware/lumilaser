#pragma once

#include <QElapsedTimer>
#include <QObject>
#include <QQmlParserStatus>
#include <QMutex>
#include <QtQml/qqmlregistration.h>

class QTimer;

class SystemInfo : public QObject, public QQmlParserStatus
{
    Q_OBJECT
    Q_PROPERTY(double percent READ percent NOTIFY percentChanged)
    Q_PROPERTY(double fps READ fps NOTIFY fpsChanged)
    Q_PROPERTY(double gpuPercent READ gpuPercent NOTIFY gpuPercentChanged)
    Q_PROPERTY(double cpuTemp READ cpuTemp NOTIFY cpuTempChanged)
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged)
    Q_INTERFACES(QQmlParserStatus)
    QML_ELEMENT

public:
    explicit SystemInfo(QObject *parent = nullptr);
    void classBegin() final {}
    void componentComplete() final;


    double percent() const;
    double fps() const { return m_fps; }

    double gpuPercent() const;
    double cpuTemp() const;
    bool enabled() const;
    void setEnabled(bool enabled);

private:
    void readAll();
    void readCpuLoad();
    void readGpuLoad();
    void readCpuTemperature();

    void setPercent(double newPercent);
    void setFps(double newFps);
    void setGpuPercent(double newPercent);
    void setCpuTemp(int newTemp);

signals:
    void percentChanged();
    void fpsChanged();
    void cpuTempChanged();
    void gpuPercentChanged();
    void enabledChanged();

private:
    double m_percent = 0;
    int m_prevIdleTime = 0;
    int m_prevTotalTime = 0;
    QMutex m_mutex;
    int m_frames = 0;
    double m_fps = 0;
    int m_cpuTemp = 0;

    double m_gpuPercent = 0;
    double m_prevGpuOnTime = 0;
    double m_prevGpuOffTime = 0;
    double m_prevGpuIdleTime = 0;
    double m_prevGpuSuspendTime = 0;
    bool m_fileDebugPrintDone = false;
    bool m_fileDebugPrintDone2 = false;
    QTimer *m_timer = nullptr;
};
