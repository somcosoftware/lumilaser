#include "QmlRepresentation.h"

#include "AppRepresentation.h"
#include "QmlSingletons.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>


QmlRepresentation::QmlRepresentation():
    _app(nullptr),
    _engine(nullptr)
{}

QmlRepresentation* QmlRepresentation::getInstance() {
    static QmlRepresentation* instance = new QmlRepresentation();
    return instance;
}

QmlRepresentation::~QmlRepresentation() {
    // The engine (and its windows and scene graph) must not outlive the application.
    delete _engine;
    delete _app;
}

const QGuiApplication* QmlRepresentation::app() const {
    return _app;
}

int QmlRepresentation::run() {
    assert(_app);
    return _app->exec();
}

void QmlRepresentation::init(int& argc, char* argv[]) {
    assert(!_app);
    assert(!_engine);
    _app = new QGuiApplication(argc, argv);
    _engine = new QQmlApplicationEngine();
}

void QmlRepresentation::initQml(AppRepresentation* appRepresentation) const {
    exposeObjectsToQml(appRepresentation);
    loadMainQml();
}

void QmlRepresentation::exposeObjectsToQml(AppRepresentation* appRepresentation) const {
    assert(_engine);
    assert(appRepresentation);
    assert(appRepresentation->parametersManager);
    assert(appRepresentation->historyManager);
    assert(appRepresentation->windowManager);
    assert(appRepresentation->stateController);
    assert(appRepresentation->humanViewController);
    // The AppControllers QML singletons (QmlSingletons.h) return these AppRepresentation-owned
    // objects. They have to be set before the first QML file that imports AppControllers loads.
    ParametersManagerForeign::instance = appRepresentation->parametersManager;
    HistoryManagerForeign::instance = appRepresentation->historyManager;
    WindowManagerForeign::instance = appRepresentation->windowManager;
    StateControllerForeign::instance = appRepresentation->stateController;
    HumanViewControllerForeign::instance = appRepresentation->humanViewController;
}

void QmlRepresentation::loadMainQml() const {
    assert(_app);
    assert(_engine);
    const QUrl url(QStringLiteral("qrc:/qt/qml/LaserMedical/main.qml"));
    auto verifyMainQml = [url](QObject* obj, const QUrl& objUrl) {
        if (!obj && url == objUrl) {
            QCoreApplication::exit(-1);
        }
    };
    QObject::connect(_engine, &QQmlApplicationEngine::objectCreated,
                     _app, verifyMainQml, Qt::QueuedConnection);
    _engine->load(url);
}
