#pragma once

class AppRepresentation;
class QGuiApplication;
class QQmlApplicationEngine;


class QmlRepresentation {
    QGuiApplication* _app;
    QQmlApplicationEngine* _engine;

    explicit QmlRepresentation();
    explicit QmlRepresentation(const QmlRepresentation&) = delete;
    QmlRepresentation& operator=(const QmlRepresentation&) = delete;

public:
    static QmlRepresentation* getInstance();
    ~QmlRepresentation();

    const QGuiApplication* app() const;
    int run();
    void init(int& argc, char* argv[]);
    void initQml(AppRepresentation* appRepresentation) const;

private:
    void exposeObjectsToQml(AppRepresentation* appRepresentation) const;
    void loadMainQml() const;
};
