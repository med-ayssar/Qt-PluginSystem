#pragma once

#include <QMetaType>
#include <QObject>
#include <cstddef>
#include <memory>

namespace core {
class PluginBackEnd;
}

namespace core::plugins {

class Plugin : public QObject {
  Q_OBJECT

  Q_PROPERTY(QString name READ name)
  Q_PROPERTY(QString icon READ icon)

 public:
  Plugin(QObject* parent = nullptr) : QObject(parent) {}
  ~Plugin() = default;

  QString name() { return m_name; }
  QString icon() { return m_iconPath; }

 private:
  QString m_name;
  QString m_iconPath;
  std::shared_ptr<PluginBackEnd> m_backend;
};
}  // namespace core::plugins

Q_DECLARE_METATYPE(core::plugins::Plugin)
