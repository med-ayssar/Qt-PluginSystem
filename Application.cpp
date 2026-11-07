#include "Application.h"

#include "LoginManager.h"
#include "ModuleCatalog.h"

#include <QGuiApplication>
#include <QIODevice>
#include <QMetaObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlNetworkAccessManagerFactory>
#include <QQuickStyle>

#include <atomic>

import auth;

namespace {

std::atomic<bool> quitRequested{false};

// OpenStreetMap drops tile requests that arrive without a User-Agent.
class TileAccessManager : public QNetworkAccessManager {
 public:
  explicit TileAccessManager(QObject* parent) : QNetworkAccessManager(parent) {}

 protected:
  QNetworkReply* createRequest(Operation operation, const QNetworkRequest& request,
                               QIODevice* outgoing) override {
    QNetworkRequest stamped(request);
    stamped.setRawHeader("User-Agent", "pluginSystems/0.1 (ground control)");
    return QNetworkAccessManager::createRequest(operation, stamped, outgoing);
  }
};

class TileAccessFactory : public QQmlNetworkAccessManagerFactory {
 public:
  QNetworkAccessManager* create(QObject* parent) override {
    return new TileAccessManager(parent);
  }
};

}  // namespace

int runQtApplication(int argc, char** argv, StartNatsRuntime startNats, StopNatsRuntime stopNats) {
  QGuiApplication app(argc, argv);
  app.setAttribute(Qt::AA_DontUseNativeMenuBar);
  QQuickStyle::setStyle("Fusion");

  QQmlApplicationEngine engine;
  static TileAccessFactory tiles;
  engine.setNetworkAccessManagerFactory(&tiles);

  QObject::connect(
      &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
      []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);

  auto loginManager = Backend{};
  auto moduleCatalog = ModuleCatalog{};
  engine.rootContext()->setContextProperty("loginManager", &loginManager);
  engine.rootContext()->setContextProperty("moduleCatalog", &moduleCatalog);
  engine.loadFromModule("MyApp", "Main");

  if (startNats != nullptr) {
    startNats(argc, argv);
  }
  const int code = quitRequested.load() ? 0 : app.exec();
  if (stopNats != nullptr) {
    stopNats();
  }
  return code;
}

void requestQtQuit() {
  quitRequested.store(true);
  if (auto* app = QGuiApplication::instance()) {
    QMetaObject::invokeMethod(app, &QGuiApplication::quit, Qt::QueuedConnection);
  }
}
