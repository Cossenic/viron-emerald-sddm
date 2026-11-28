#pragma once

#include <QObject>
#include <QVariantList>

class StorageVolumes : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList volumes READ volumes NOTIFY volumesChanged)

public:
    explicit StorageVolumes(QObject *parent = nullptr);

    QVariantList volumes() const;

    Q_INVOKABLE void refresh();

signals:
    void volumesChanged();

private:
    QVariantList m_volumes;
};
