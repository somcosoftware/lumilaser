#pragma once

#include <QObject>


class WindowManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(double baseItemSize READ baseItemSize CONSTANT)
    Q_PROPERTY(double baseMarginsSize READ baseMarginsSize CONSTANT)
    Q_PROPERTY(double fontSize READ fontSize CONSTANT)
    Q_PROPERTY(double fontSizeVeryBig READ fontSizeVeryBig CONSTANT)
    Q_PROPERTY(QString modelSource READ modelSource CONSTANT)
    Q_PROPERTY(bool fullScreenMode READ fullScreenMode WRITE setFullScreenMode NOTIFY fullScreenModeChanged FINAL)
    Q_PROPERTY(bool showSystemInfo READ showSystemInfo WRITE setShowSystemInfo NOTIFY showSystemInfoChanged FINAL)

public:
    explicit WindowManager();

    double baseItemSize() const;
    double baseMarginsSize() const;
    double fontSize() const;
    double fontSizeVeryBig() const;
    QString modelSource() const;

    bool fullScreenMode() const;
    Q_INVOKABLE void setFullScreenMode(bool newFullScreenMode);

    bool showSystemInfo() const;
    Q_INVOKABLE void setShowSystemInfo(bool newShowSystemInfo);

signals:
    void fullScreenModeChanged();
    void showSystemInfoChanged();

private:
    bool m_fullScreenMode = true;
    bool m_showSystemInfo = false;
};
