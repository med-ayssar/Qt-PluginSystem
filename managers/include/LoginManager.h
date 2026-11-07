#ifndef LOGINMANAGER_H
#define LOGINMANAGER_H

#include <QDebug>
#include <QObject>
#include <QString>
#include <QThread>
#include <QThreadPool>
#include <QTimer>
#include <QVariant>
#include <utility>

class Backend : public QObject {
  Q_OBJECT
 public:
  explicit Backend(QObject* parent = nullptr) : QObject(parent) {}

  // 1. Function QML can call
  Q_INVOKABLE void verify(const QString& userName, const QString& pwd) {
    QThreadPool::globalInstance()->start(
        [name = std::move(userName), password = std::move(pwd), this]() {
          // 1. Simulate wait
          QThread::msleep(1000);

          // 2. Logic
          auto map = QVariantMap{};
          if (name == "Ayssar" or name == "Negar") {
            map["found"] = true;
            map["name"] = name;
            map["letter"] = name[0];
            emit ready(map);
            return;
          }
          map["found"] = false;
          map["what"] = QStringLiteral("Operator '%1' is not recognized").arg(name);

          emit ready(map);
          // 3. Send result back to QML
        });
  }

 signals:
  void ready(QVariantMap message);
};
#endif  // LOGINMANAGER_H
