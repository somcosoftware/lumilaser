#pragma once

#include <QObject>

class HumanViewController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool modelRotationEnabled READ modelRotationEnabled WRITE setModelRotationEnabled NOTIFY modelRotationEnabledChanged FINAL)

public:
    explicit HumanViewController();
    explicit HumanViewController(const HumanViewController&) = delete;
    HumanViewController& operator=(const HumanViewController&) = delete;

    bool modelRotationEnabled() const;
    Q_INVOKABLE void setModelRotationEnabled(bool newModelRotationEnabled);

signals:
    void modelRotationEnabledChanged();

private:
    bool m_modelRotationEnabled = true;
};
