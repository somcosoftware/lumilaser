#pragma once

#include <QObject>
#include <QList>
#include <QQmlListProperty>
#include <QtQml/qqmlregistration.h>

class Record : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString operationName READ operationName CONSTANT)
    Q_PROPERTY(QString operationDate READ operationDate CONSTANT)
    Q_PROPERTY(int time READ time CONSTANT)
    Q_PROPERTY(double power READ power CONSTANT)
    Q_PROPERTY(int dutyCycle READ dutyCycle CONSTANT)
    Q_PROPERTY(double fluence READ fluence CONSTANT)
    // True when the procedure was stopped before the time ran out; `time` is then the time delivered.
    Q_PROPERTY(bool stopped READ stopped CONSTANT)
    QML_ANONYMOUS

public:
    explicit Record(QString operationName, QString operationDate, int time, double power, int dutyCycle, double fluence, bool stopped, QObject* parent = nullptr)
        : QObject(parent),
        _time(time),
        _power(power),
        _dutyCycle(dutyCycle),
        _fluence(fluence),
        _stopped(stopped),
        _operationName(operationName),
        _operationDate(operationDate) {}

    QString operationName() const { return _operationName; };
    QString operationDate() const { return _operationDate; };
    int time() const { return _time; }
    double power() const { return _power; }
    int dutyCycle() const { return _dutyCycle; }
    double fluence() const { return _fluence; }
    bool stopped() const { return _stopped; }

private:
    const int _time;
    const double _power;
    const int _dutyCycle;
    const double _fluence;
    const bool _stopped;
    const QString _operationName;
    const QString _operationDate;
};

class HistoryManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(QQmlListProperty<Record> history READ history NOTIFY historyChanged)

public:
    explicit HistoryManager(QObject* parent = nullptr);
    ~HistoryManager();

    QQmlListProperty<Record> history();
    void pushRecord(const QString& operationName, const QString& operationDate, int time, double power, int dutyCycle, double fluence, bool stopped);

signals:
    void historyChanged();

private:
    QList<Record*> _history;

    // Required for QQmlListProperty
    static qsizetype countRecords(QQmlListProperty<Record>* list);
    static Record* atRecord(QQmlListProperty<Record>* list, qsizetype index);
};
