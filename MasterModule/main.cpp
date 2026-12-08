#include <QCommandLineParser>
#include "SubModules/QmlRepresentation.h"
#include "SubModules/AppRepresentation.h"
#include "SubModules/WindowManager.h"

#include <QDebug>

#ifdef Q_OS_UNIX
#include <QSocketNotifier>
#include <csignal>
#include <sys/socket.h>
#include <unistd.h>
#endif

using namespace Qt::Literals::StringLiterals;

#ifdef Q_OS_UNIX
namespace {

int g_quitSignalFds[2] = {-1, -1};

void onQuitSignal(int) {
    const char byte = 1;
    // Only async-signal-safe calls here: wake the event loop through the socket.
    [[maybe_unused]] const auto written = ::write(g_quitSignalFds[0], &byte, sizeof byte);
}

// SIGTERM (systemctl stop, kill), SIGINT (Ctrl+C) and SIGHUP would end the process without
// aboutToQuit, so the LED/laser switch-off would not run. Turn them into a normal quit.
// The same signal sent again uses the default action (SA_RESETHAND), so a stuck app can still be killed.
void quitOnTerminationSignals() {
    if (::socketpair(AF_UNIX, SOCK_STREAM, 0, g_quitSignalFds) != 0) {
        qWarning() << "Couldn't create the signal socket: termination signals skip the LED/laser switch-off";
        return;
    }
    auto *notifier = new QSocketNotifier(g_quitSignalFds[1], QSocketNotifier::Read, QCoreApplication::instance());
    QObject::connect(notifier, &QSocketNotifier::activated, notifier, [] {
        char byte;
        [[maybe_unused]] const auto bytesRead = ::read(g_quitSignalFds[1], &byte, sizeof byte);
        qInfo() << "Termination signal received: quitting";
        QCoreApplication::quit();
    });

    struct sigaction action {};
    action.sa_handler = onQuitSignal;
    sigemptyset(&action.sa_mask);
    action.sa_flags = SA_RESTART | SA_RESETHAND;
    ::sigaction(SIGTERM, &action, nullptr);
    ::sigaction(SIGINT, &action, nullptr);

    // SIGHUP: the terminal or SSH session closed. Left ignored if the caller ignores it (nohup).
    struct sigaction current {};
    if (::sigaction(SIGHUP, nullptr, &current) == 0 && current.sa_handler != SIG_IGN)
        ::sigaction(SIGHUP, &action, nullptr);
}

}
#endif

int main(int argc, char *argv[]) {
#ifdef LM_DEBUG_ONLY
    qInfo() << "LM_APP_NAME: \t\t" << LM_APP_NAME;
    qInfo() << "LM_APP_MARKETING_NAME: \t" << LM_APP_MARKETING_NAME;
    qInfo() << "LM_APP_VERSION: \t\t" << LM_APP_VERSION;
    qInfo() << "LM_APP_PATH: \t\t" << LM_APP_PATH;
    qInfo() << "LM_APP_BUILD_TYPE: \t\t" << LM_APP_BUILD_TYPE;
    qInfo() << "[LM_DEBUG_ONLY] option is \t ON";
#endif
    auto* qml = QmlRepresentation::getInstance();
    qml->init(argc, argv);
#ifdef Q_OS_UNIX
    quitOnTerminationSignals();
#endif

    auto* app = AppRepresentation::getInstance();

    QCommandLineParser parser;
    parser.addHelpOption();

    // Fullscreen is the default; -f is accepted so it can be stated explicitly.
    const QCommandLineOption fullscreenOption({"f", "full-screen"}, u"Enable fullscreen mode"_s);
    const QCommandLineOption windowedOption({"w", "window"}, u"Disable fullscreen mode"_s);
    parser.addOptions({fullscreenOption, windowedOption});

    parser.process(QCoreApplication::arguments());

    app->windowManager->setFullScreenMode(!parser.isSet(windowedOption));

    qml->initQml(app);
    const auto exitCode = qml->run();
    delete qml;
    delete app;
    return exitCode;
}
