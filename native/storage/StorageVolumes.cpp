#include "StorageVolumes.h"

#include <QStorageInfo>
#include <QVariantMap>
#include <QHash>
#include <QVector>
#include <QDir>
#include <algorithm>

namespace {

struct VolumeRecord {
    QString mountPoint;
    QString device;
    QString filesystem;
    qint64 total = 0;
    qint64 free = 0;
    qint64 available = 0;
};

bool preferredMount(const VolumeRecord &candidate,
                    const VolumeRecord &current)
{
    if (candidate.mountPoint == "/")
        return true;

    if (current.mountPoint == "/")
        return false;

    return candidate.mountPoint.length() < current.mountPoint.length();
}

}

StorageVolumes::StorageVolumes(QObject *parent)
    : QObject(parent)
{
    refresh();
}

QVariantList StorageVolumes::volumes() const
{
    return m_volumes;
}

void StorageVolumes::refresh()
{
    QHash<QString, VolumeRecord> uniqueDevices;

    const auto mounted = QStorageInfo::mountedVolumes();

    for (QStorageInfo storage : mounted) {
        storage.refresh();

        if (!storage.isValid() || !storage.isReady())
            continue;

        const QString device =
            QString::fromLocal8Bit(storage.device()).trimmed();

        const QString mount =
            QDir::cleanPath(storage.rootPath());

        const QString filesystem =
            QString::fromLocal8Bit(storage.fileSystemType()).toLower();

        // Only report actual device-backed filesystems.
        // This excludes tmpfs, proc, sysfs, overlay and similar mounts.
        if (!device.startsWith("/dev/"))
            continue;

        if (filesystem.isEmpty() ||
            filesystem == "proc" ||
            filesystem == "sysfs" ||
            filesystem == "devtmpfs" ||
            filesystem == "tmpfs" ||
            filesystem == "overlay" ||
            filesystem == "squashfs" ||
            filesystem == "autofs" ||
            filesystem == "fusectl")
            continue;

        const qint64 total = storage.bytesTotal();
        const qint64 free = storage.bytesFree();
        const qint64 available = storage.bytesAvailable();

        if (total <= 0 || free < 0)
            continue;

        VolumeRecord candidate;
        candidate.mountPoint = mount;
        candidate.device = device;
        candidate.filesystem = filesystem;
        candidate.total = total;
        candidate.free = qMin(free, total);
        candidate.available = qBound(
            qint64(0), available, candidate.free);

        // Multiple Btrfs subvolume mounts can refer to one device.
        // Keep only one representative entry per device.
        if (!uniqueDevices.contains(device) ||
            preferredMount(candidate, uniqueDevices.value(device))) {
            uniqueDevices.insert(device, candidate);
        }
    }

    QVector<VolumeRecord> records;
    records.reserve(uniqueDevices.size());

    for (const VolumeRecord &record : uniqueDevices)
        records.append(record);

    std::sort(records.begin(), records.end(),
              [](const VolumeRecord &a, const VolumeRecord &b) {
        if (a.mountPoint == b.mountPoint)
            return false;
        if (a.mountPoint == "/")
            return true;
        if (b.mountPoint == "/")
            return false;
        return a.mountPoint < b.mountPoint;
    });

    QVariantList result;

    for (const VolumeRecord &record : records) {
        const qint64 used = record.total - record.free;

        QVariantMap item;
        item.insert("mountPoint", record.mountPoint);
        item.insert("device", record.device);
        item.insert("filesystem", record.filesystem);
        item.insert("totalBytes", record.total);
        item.insert("usedBytes", used);
        item.insert("freeBytes", record.free);
        item.insert("availableBytes", record.available);
        item.insert("usagePercent",
                    (static_cast<double>(used) /
                     static_cast<double>(record.total)) * 100.0);

        result.append(item);
    }

    if (result != m_volumes) {
        m_volumes = result;
        emit volumesChanged();
    }
}
