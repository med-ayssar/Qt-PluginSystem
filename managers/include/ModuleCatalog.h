#ifndef MODULECATALOG_H
#define MODULECATALOG_H

#include <QAbstractListModel>
#include <QHash>
#include <QList>
#include <QString>
#include <QVariantMap>

// Installed modules the spotlight can place on the canvas.
class ModuleCatalog : public QAbstractListModel {
  Q_OBJECT
  Q_PROPERTY(int moduleCount READ moduleCount CONSTANT)

 public:
  enum Role { IdRole = Qt::UserRole + 1, NameRole, SummaryRole };
  Q_ENUM(Role)

  explicit ModuleCatalog(QObject* parent = nullptr) : QAbstractListModel(parent) {
    registerBuiltins();
  }

  int moduleCount() const { return static_cast<int>(modules_.size()); }

  int rowCount(const QModelIndex& parent = QModelIndex()) const override {
    if (parent.isValid())
      return 0;
    return moduleCount();
  }

  QVariant data(const QModelIndex& index, int role) const override {
    if (!index.isValid() || index.row() < 0 || index.row() >= moduleCount())
      return {};
    const Entry& entry = modules_.at(index.row());
    switch (role) {
      case IdRole:
        return entry.id;
      case NameRole:
      case Qt::DisplayRole:
        return entry.name;
      case SummaryRole:
        return entry.summary;
      default:
        return {};
    }
  }

  QHash<int, QByteArray> roleNames() const override {
    return {
        {IdRole, "moduleId"},
        {NameRole, "name"},
        {SummaryRole, "summary"},
    };
  }

  Q_INVOKABLE QVariantMap moduleAt(int index) const {
    QVariantMap map;
    if (index < 0 || index >= moduleCount())
      return map;
    const Entry& entry = modules_.at(index);
    map.insert(QStringLiteral("id"), entry.id);
    map.insert(QStringLiteral("name"), entry.name);
    map.insert(QStringLiteral("summary"), entry.summary);
    return map;
  }

 private:
  struct Entry {
    QString id;
    QString name;
    QString summary;
  };

  void add(const QString& id, const QString& name, const QString& summary) {
    modules_.append(Entry{id, name, summary});
  }

  void registerBuiltins() {
    add(QStringLiteral("fighter"), QStringLiteral("Fighter"),
        QStringLiteral("3D fighter jet"));
    add(QStringLiteral("scan"), QStringLiteral("Scan"),
        QStringLiteral("Scanned sink"));
  }

  QList<Entry> modules_;
};

#endif
