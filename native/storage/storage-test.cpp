#include "StorageVolumes.h"

#include <QCoreApplication>
#include <QTextStream>
#include <QVariantMap>

static QString formatBytes(qint64 bytes)
{
    const double gib = static_cast<double>(bytes) /
                       (1024.0 * 1024.0 * 1024.0);

    return QString::number(gib, 'f', 2) + " GiB";
}

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);
    QTextStream out(stdout);

    StorageVolumes storage;
    const QVariantList volumes = storage.volumes();

    out << "Viron Storage Telemetry Diagnostic\n";
    out << "Detected physical mounted volumes: "
        << volumes.size() << "\n\n";

    for (const QVariant &entry : volumes) {
        const QVariantMap volume = entry.toMap();

        out << "Mount: " << volume.value("mountPoint").toString() << '\n'
            << "Device: " << volume.value("device").toString() << '\n'
            << "Filesystem: " << volume.value("filesystem").toString() << '\n'
            << "Total: " << formatBytes(
                   volume.value("totalBytes").toLongLong()) << '\n'
            << "Used: " << formatBytes(
                   volume.value("usedBytes").toLongLong()) << '\n'
            << "Free: " << formatBytes(
                   volume.value("freeBytes").toLongLong()) << '\n'
            << "Available: " << formatBytes(
                   volume.value("availableBytes").toLongLong()) << '\n'
            << "Usage: " << QString::number(
                   volume.value("usagePercent").toDouble(), 'f', 1)
            << "%\n"
            << "------------------------------------\n";
    }

    return 0;
}
