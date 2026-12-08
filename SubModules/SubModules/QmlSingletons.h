#pragma once

#include "HistoryManager.h"
#include "HumanViewController.h"
#include "ParametersManager.h"
#include "StateController.h"
#include "WindowManager.h"

#include <QJSEngine>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;

// QML singletons of the AppControllers module.
//
// AppRepresentation creates and owns the managers. Each struct below registers one of them as a
// QML singleton (QML_FOREIGN + QML_NAMED_ELEMENT keeps the C++ class name as the QML name).
// QmlRepresentation sets `instance` before the engine loads any QML; create() then hands that
// object to the engine with C++ ownership, so the engine never deletes it.
// See https://doc.qt.io/qt-6/qml-singleton.html#exposing-an-existing-object-as-a-singleton

namespace QmlSingletons {

template <typename T>
T* existingInstance(T* instance, QJSEngine*& boundEngine, QJSEngine* engine) {
    // The instance has to exist before it is used (also in Release). It is never replaced.
    if (!instance)
        qFatal("QML singleton requested before QmlRepresentation set its instance");
    // The engine has to live in the same thread as the instance.
    Q_ASSERT(engine->thread() == instance->thread());
    // Only one engine may use the instance.
    Q_ASSERT(!boundEngine || boundEngine == engine);
    boundEngine = engine;

    QJSEngine::setObjectOwnership(instance, QJSEngine::CppOwnership);
    return instance;
}

} // namespace QmlSingletons

struct ParametersManagerForeign {
    Q_GADGET
    QML_FOREIGN(ParametersManager)
    QML_NAMED_ELEMENT(ParametersManager)
    QML_SINGLETON
public:
    inline static ParametersManager* instance = nullptr;
    static ParametersManager* create(QQmlEngine*, QJSEngine* engine) {
        return QmlSingletons::existingInstance(instance, s_engine, engine);
    }
private:
    inline static QJSEngine* s_engine = nullptr;
};

struct HistoryManagerForeign {
    Q_GADGET
    QML_FOREIGN(HistoryManager)
    QML_NAMED_ELEMENT(HistoryManager)
    QML_SINGLETON
public:
    inline static HistoryManager* instance = nullptr;
    static HistoryManager* create(QQmlEngine*, QJSEngine* engine) {
        return QmlSingletons::existingInstance(instance, s_engine, engine);
    }
private:
    inline static QJSEngine* s_engine = nullptr;
};

struct WindowManagerForeign {
    Q_GADGET
    QML_FOREIGN(WindowManager)
    QML_NAMED_ELEMENT(WindowManager)
    QML_SINGLETON
public:
    inline static WindowManager* instance = nullptr;
    static WindowManager* create(QQmlEngine*, QJSEngine* engine) {
        return QmlSingletons::existingInstance(instance, s_engine, engine);
    }
private:
    inline static QJSEngine* s_engine = nullptr;
};

struct StateControllerForeign {
    Q_GADGET
    QML_FOREIGN(StateController)
    QML_NAMED_ELEMENT(StateController)
    QML_SINGLETON
public:
    inline static StateController* instance = nullptr;
    static StateController* create(QQmlEngine*, QJSEngine* engine) {
        return QmlSingletons::existingInstance(instance, s_engine, engine);
    }
private:
    inline static QJSEngine* s_engine = nullptr;
};

struct HumanViewControllerForeign {
    Q_GADGET
    QML_FOREIGN(HumanViewController)
    QML_NAMED_ELEMENT(HumanViewController)
    QML_SINGLETON
public:
    inline static HumanViewController* instance = nullptr;
    static HumanViewController* create(QQmlEngine*, QJSEngine* engine) {
        return QmlSingletons::existingInstance(instance, s_engine, engine);
    }
private:
    inline static QJSEngine* s_engine = nullptr;
};
