#include "Protocol.h"


Protocol::Protocol(QString name,
                   QString imageSource,
                   int recommendedTime,
                   double recommendedPower,
                   int recommendedDutyCycle,
                   double recommendedFluence)
    : _name(name),
    _imageSource(imageSource),
    _recommendedTime(recommendedTime),
    _recommendedPower(recommendedPower),
    _recommendedDutyCycle(recommendedDutyCycle),
    _recommendedFluence(recommendedFluence) {
}

QString Protocol::name() const {
    return _name;
}

QString Protocol::imageSource() const {
    return _imageSource;
}

int Protocol::recommendedTime() const {
    return _recommendedTime;
}

double Protocol::recommendedPower() const {
    return _recommendedPower;
}

int Protocol::recommendedDutyCycle() const {
    return _recommendedDutyCycle;
}

double Protocol::recommendedFluence() const {
    return _recommendedFluence;
}
