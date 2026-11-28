import QtQuick 2.15
import Viron.Storage 1.0

Item {
    id: tel

    property bool active: true

    property real cpuPercent: -1
    property real memUsedKb: -1
    property real memTotalKb: -1
    property string cpuModel: ""

    property real diskUsedBytes: -1
    property real diskTotalBytes: -1
    property real diskFreeBytes: -1
    property real diskPercent: -1
    property string diskMountPoint: ""

    property bool probed: false
    property bool anyData: false
    property int _failures: 0
    property int _samples: 0

    readonly property real memPercent:
        memTotalKb > 0 && memUsedKb >= 0
        ? (memUsedKb / memTotalKb) * 100 : -1

    function updateStorage() {
        var volumes = storage.volumes
        var selected = null

        for (var i = 0; i < volumes.length; ++i) {
            if (volumes[i].mountPoint === "/") {
                selected = volumes[i]
                break
            }
        }

        if (!selected && volumes.length > 0)
            selected = volumes[0]

        if (!selected) {
            diskUsedBytes = -1
            diskTotalBytes = -1
            diskFreeBytes = -1
            diskPercent = -1
            diskMountPoint = ""
            return
        }

        diskUsedBytes = selected.usedBytes
        diskTotalBytes = selected.totalBytes
        diskFreeBytes = selected.freeBytes
        diskPercent = selected.usagePercent
        diskMountPoint = selected.mountPoint
        anyData = true
    }

    function sample() {
        storage.refresh()
        updateStorage()

        systemTelemetry.refresh()

        cpuPercent = systemTelemetry.cpuPercent
        memUsedKb = systemTelemetry.memUsedKb
        memTotalKb = systemTelemetry.memTotalKb
        cpuModel = systemTelemetry.cpuModel

        if (memTotalKb > 0 || cpuPercent >= 0 || cpuModel.length > 0)
            anyData = true

        if (!probed)
            probed = true

        _samples++

        if (!anyData && ++_failures >= 2)
            timer.stop()
    }

    StorageVolumes {
        id: storage

        Component.onCompleted: tel.updateStorage()
        onVolumesChanged: tel.updateStorage()
    }

    SystemTelemetry {
        id: systemTelemetry
    }

    Timer {
        id: timer

        interval: tel._samples < 3 ? 1000
                : (tel._samples < 60 ? 3000 : 30000)

        repeat: true
        running: tel.active
        triggeredOnStart: true
        onTriggered: tel.sample()
    }
}
