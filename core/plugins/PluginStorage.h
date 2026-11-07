
#pragma once

#include <QAbstractListModel>
#include <QMetaEnum>
#include <QObject>
#include <cstddef>
#include <memory>

#include "Plugin.h"

namespace core::plugins {
class Plugin;

class PluginStorage : public QAbstractListModel {
  Q_OBJECT

 public:
  enum Roles { ApplicationName = Qt::DisplayRole + 1, ApplicationIcon };
  Q_ENUM(Roles)

  PluginStorage(QObject* parent = nullptr);
  ~PluginStorage() = default;

protected:
  int rowCount(const QModelIndex& index) const;
  QVariant data(const QModelIndex& index, int role) const;
  QVariant headerData(int section, Qt::Orientation orientation, int role) const;
  Qt::ItemFlags flags(const QModelIndex& index) const;
  bool hasChildren(const QModelIndex& index) const;

public:
  void addPlugin(std::unique_ptr<Plugin> plg);
  std::unique_ptr<Plugin> pop();
  std::unique_ptr<Plugin> popFront();

 private:
  QVector<std::unique_ptr<Plugin>> plugins;
};

}  // namespace core::plugins
