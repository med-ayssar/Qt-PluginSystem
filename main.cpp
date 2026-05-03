#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include "LoginManager.h"


import  auth;
int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setAttribute(Qt::AA_DontUseNativeMenuBar);
    QQuickStyle::setStyle("Fusion");

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    auto loginManager = Backend{};
    engine.rootContext()->setContextProperty("loginManager", &loginManager);
    engine.loadFromModule("MyApp", "Main");

    return app.exec();
}
