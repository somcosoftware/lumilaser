#include "HistoryManager.h"

HistoryManager::HistoryManager(QObject* parent)
    : QObject(parent) {}

HistoryManager::~HistoryManager() {
    qDeleteAll(_history); // clean up dynamically allocated records
}

QQmlListProperty<Record> HistoryManager::history() {
    return QQmlListProperty<Record>(this, this,
                                    &HistoryManager::countRecords,
                                    &HistoryManager::atRecord);
}

qsizetype HistoryManager::countRecords(QQmlListProperty<Record>* list) {
    return static_cast<HistoryManager*>(list->data)->_history.size();
}

Record* HistoryManager::atRecord(QQmlListProperty<Record>* list, qsizetype index) {
    return static_cast<HistoryManager*>(list->data)->_history.at(index);
}

void HistoryManager::pushRecord(const QString &operationName,
                                const QString &operationDate,
                                int time,
                                double power,
                                int dutyCycle,
                                double fluence,
                                bool stopped)
{
    auto* rec = new Record(operationName, operationDate, time, power, dutyCycle, fluence, stopped, this); // parented to HistoryManager
    _history.prepend(rec);
    emit historyChanged();
}
