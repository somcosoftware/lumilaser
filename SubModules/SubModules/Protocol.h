#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>


class Protocol : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(QString imageSource READ imageSource CONSTANT)
    QML_ANONYMOUS

public:
    Protocol(QString name,
             QString imageSource,
             int recommendedTime,
             double recommendedPower,
             int recommendedDutyCycle,
             double recommendedFluence);

    QString name() const;
    QString imageSource() const;
    int recommendedTime() const;
    double recommendedPower() const;
    int recommendedDutyCycle() const;
    double recommendedFluence() const;

private:
    const QString _name;
    const QString _imageSource;

    const int _recommendedTime = 0;
    const double _recommendedPower = 0.0;
    const int _recommendedDutyCycle = 0;
    const double _recommendedFluence = 0.0;
};

// Tells the QML tools that ParametersManager::predefinedProtocols (QList<Protocol*>) is a list of
// Protocol objects. The engine handles the list at run time either way.
struct ProtocolListForeign {
    Q_GADGET
    QML_FOREIGN(QList<Protocol*>)
    QML_ANONYMOUS
    QML_SEQUENTIAL_CONTAINER(Protocol*)
};
