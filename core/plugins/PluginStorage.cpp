#include "PluginStorage.h"

namespace core::plugins {

void PluginStorage::addPlugin(std::unique_ptr<Plugin> plg) {
    auto row = plugins.size();
    beginInsertRows(QModelIndex(), row, row);
    plugins.append(plg.release());
    endInsertRows();
}

std::unique_ptr<Plugin> PluginStorage::pop() {
    if (plugins.isEmpty()) {
        return nullptr;
    }
    beginRemoveRows(QModelIndex(), 0, 0);
    auto plg = plugins.takeLast();
    endRemoveRows();
    return plg;
}

std::unique_ptr<Plugin> PluginStorage::popFront() {
    if (plugins.isEmpty()) {
        return nullptr;
    }
    auto row = 0;
    beginRemoveRows(QModelIndex(), row, row);
    auto plg = plugins.takeFirst();
    endRemoveRows();
    return plg;
}

// MUST override: rowCount()
int PluginStorage::rowCount(const QModelIndex&) const {
    return plugins.size();
}

// MUST override: data() 
QVariant PluginStorage::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || row >= plugins.size()) {
        return QVariant();
    }
    if (role == Qt::DisplayRole) {
        return plugins.value(index.row())->appName();
    } else if (role == Qt::DecorationRole) {
        // Optional - return icon if needed
        return {};
    } else if (role == ApplicationName) {
        return QVariant(plugins.value(index.row())->appName());
    } else if (role == ApplicationIcon) {
        // Return icon if applicable
        return {};
    }
    return QVariant();
}

// OPTIONAL: headerData()
QVariant PluginStorage::headerData(int section, Qt::Orientation orientation, int role) const {
    if (orientation == Qt::Horizontal && role == Qt::DisplayRole) {
        return "Installed Plugins";
    }
    return QVariant();
}

// OPTIONAL: flags()
Qt::ItemFlags PluginStorage::flags(const QModelIndex& index) const {
    if (!index.isValid()) {
        return Qt::NoItemFlags;
    }
    return QAbstractListModel::flags(index) | Qt::ItemIsUserCheckable;
}

// OPTIONAL: hasChildren()
bool PluginStorage::hasChildren(const QModelIndex&) const {
    return false;
}

} // namespace core::plugins
