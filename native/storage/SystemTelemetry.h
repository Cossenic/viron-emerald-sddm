#pragma once

#include <QObject>
#include <QString>
#include <QByteArray>

class SystemTelemetry : public QObject
{
    Q_OBJECT

    Q_PROPERTY(qreal cpuPercent
               READ cpuPercent
               NOTIFY telemetryChanged)

    Q_PROPERTY(qreal memUsedKb
               READ memUsedKb
               NOTIFY telemetryChanged)

    Q_PROPERTY(qreal memTotalKb
               READ memTotalKb
               NOTIFY telemetryChanged)

    Q_PROPERTY(QString cpuModel
               READ cpuModel
               NOTIFY telemetryChanged)

public:
    explicit SystemTelemetry(QObject *parent = nullptr);

    qreal cpuPercent() const;
    qreal memUsedKb() const;
    qreal memTotalKb() const;
    QString cpuModel() const;

    Q_INVOKABLE void refresh();

signals:
    void telemetryChanged();

private:
    bool updateCpu(const QByteArray &data);
    bool updateMemory(const QByteArray &data);
    void updateCpuModel(const QByteArray &data);

    qreal m_cpuPercent = -1.0;
    qreal m_memUsedKb = -1.0;
    qreal m_memTotalKb = -1.0;

    QString m_cpuModel;

    quint64 m_previousTotal = 0;
    quint64 m_previousIdle = 0;

    bool m_hasPreviousCpuSample = false;
};
