#include "SystemTelemetry.h"

#include <QFile>
#include <QByteArrayList>

namespace {

QByteArray readProcFile(const QString &path)
{
    QFile file(path);

    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return {};

    return file.readAll();
}

}

SystemTelemetry::SystemTelemetry(QObject *parent)
    : QObject(parent)
{
}

qreal SystemTelemetry::cpuPercent() const
{
    return m_cpuPercent;
}

qreal SystemTelemetry::memUsedKb() const
{
    return m_memUsedKb;
}

qreal SystemTelemetry::memTotalKb() const
{
    return m_memTotalKb;
}

QString SystemTelemetry::cpuModel() const
{
    return m_cpuModel;
}

bool SystemTelemetry::updateCpu(const QByteArray &data)
{
    const QList<QByteArray> lines = data.split('\n');

    if (lines.isEmpty())
        return false;

    const QList<QByteArray> fields =
        lines.first().simplified().split(' ');

    if (fields.size() < 5 || fields.first() != "cpu")
        return false;

    quint64 total = 0;

    // Count user, nice, system, idle, iowait, irq, softirq and steal.
    const int count = qMin(fields.size() - 1, 8);

    for (int i = 1; i <= count; ++i) {
        bool ok = false;
        const quint64 value = fields.at(i).toULongLong(&ok);

        if (!ok)
            return false;

        total += value;
    }

    bool idleOk = false;
    const quint64 idle = fields.at(4).toULongLong(&idleOk);

    if (!idleOk)
        return false;

    quint64 idleTotal = idle;

    if (fields.size() > 5) {
        bool ioWaitOk = false;
        const quint64 ioWait =
            fields.at(5).toULongLong(&ioWaitOk);

        if (!ioWaitOk)
            return false;

        idleTotal += ioWait;
    }

    if (m_hasPreviousCpuSample &&
        total > m_previousTotal &&
        idleTotal >= m_previousIdle) {
        const quint64 totalDelta = total - m_previousTotal;
        const quint64 idleDelta = idleTotal - m_previousIdle;

        if (totalDelta > 0 && idleDelta <= totalDelta) {
            const qreal usage =
                (1.0 - static_cast<qreal>(idleDelta) /
                           static_cast<qreal>(totalDelta)) * 100.0;

            m_cpuPercent = qBound(0.0, usage, 100.0);
        } else {
            m_cpuPercent = -1.0;
        }
    } else {
        m_cpuPercent = -1.0;
    }

    m_previousTotal = total;
    m_previousIdle = idleTotal;
    m_hasPreviousCpuSample = true;

    return true;
}

bool SystemTelemetry::updateMemory(const QByteArray &data)
{
    qint64 total = -1;
    qint64 available = -1;

    const QList<QByteArray> lines = data.split('\n');

    for (const QByteArray &line : lines) {
        const QList<QByteArray> fields =
            line.simplified().split(' ');

        if (fields.size() < 2)
            continue;

        bool ok = false;
        const qint64 value = fields.at(1).toLongLong(&ok);

        if (!ok)
            continue;

        if (fields.at(0) == "MemTotal:")
            total = value;
        else if (fields.at(0) == "MemAvailable:")
            available = value;
    }

    if (total <= 0 || available < 0)
        return false;

    available = qBound(qint64(0), available, total);

    m_memTotalKb = static_cast<qreal>(total);
    m_memUsedKb = static_cast<qreal>(total - available);

    return true;
}

void SystemTelemetry::updateCpuModel(const QByteArray &data)
{
    if (!m_cpuModel.isEmpty())
        return;

    const QList<QByteArray> lines = data.split('\n');

    for (const QByteArray &line : lines) {
        const int separator = line.indexOf(':');

        if (separator < 0)
            continue;

        const QByteArray key =
            line.left(separator).trimmed();

        if (key != "model name" &&
            key != "Hardware" &&
            key != "Model")
            continue;

        const QString value =
            QString::fromLocal8Bit(
                line.mid(separator + 1).trimmed());

        if (!value.isEmpty()) {
            m_cpuModel = value;
            return;
        }
    }
}

void SystemTelemetry::refresh()
{
    const QByteArray cpuData = readProcFile("/proc/stat");
    const QByteArray memoryData = readProcFile("/proc/meminfo");
    const QByteArray modelData = readProcFile("/proc/cpuinfo");

    if (cpuData.isEmpty() || !updateCpu(cpuData)) {
        m_cpuPercent = -1.0;
        m_previousTotal = 0;
        m_previousIdle = 0;
        m_hasPreviousCpuSample = false;
    }

    if (memoryData.isEmpty() || !updateMemory(memoryData)) {
        m_memUsedKb = -1.0;
        m_memTotalKb = -1.0;
    }

    if (!modelData.isEmpty())
        updateCpuModel(modelData);

    emit telemetryChanged();
}
