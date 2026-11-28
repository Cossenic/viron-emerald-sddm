#include "StorageVolumes.h"
#include "SystemTelemetry.h"

#include <QQmlExtensionPlugin>
#include <qqml.h>

class VironStoragePlugin final : public QQmlExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)

public:
    void registerTypes(const char *uri) override
    {
        qmlRegisterType<StorageVolumes>(
            uri, 1, 0, "StorageVolumes");

        qmlRegisterType<SystemTelemetry>(
            uri, 1, 0, "SystemTelemetry");
    }
};

#include "VironStoragePlugin.moc"
