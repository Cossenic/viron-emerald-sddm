import QtQuick 2.15

Column {
    id: meters

    property Theme theme
    property Item telemetry
    property bool detailed: true

    spacing: theme ? theme.s(detailed ? 12 : 10) : 12

    function gb(kb) {
        return (kb / 1048576).toFixed(1)
    }

    function size(bytes) {
        var gib = bytes / 1073741824

        return gib >= 1024
            ? (gib / 1024).toFixed(1) + " TiB"
            : gib.toFixed(1) + " GiB"
    }

    Meter {
        width: parent.width
        theme: meters.theme
        icon: "cpu"
        title: "CPU"
        unavailable: !telemetry || !telemetry.anyData
        fraction: telemetry && telemetry.cpuPercent >= 0
                  ? telemetry.cpuPercent / 100 : -1
        valueText: telemetry && telemetry.cpuPercent >= 0
                   ? Math.round(telemetry.cpuPercent) + "%"
                   : "Measuring…"
        caption: meters.detailed && telemetry
                 ? telemetry.cpuModel : ""
    }

    Meter {
        width: parent.width
        theme: meters.theme
        icon: "ram"
        title: "Memory"
        unavailable: !telemetry || telemetry.memPercent < 0
        fraction: telemetry && telemetry.memPercent >= 0
                  ? telemetry.memPercent / 100 : -1
        valueText: telemetry && telemetry.memPercent >= 0
                   ? meters.gb(telemetry.memUsedKb) + " / "
                     + meters.gb(telemetry.memTotalKb) + " GB"
                   : ""
        caption: ""
    }

    Meter {
        width: parent.width
        theme: meters.theme
        icon: "disk"
        title: "Storage"
        unavailable: !telemetry || telemetry.diskTotalBytes <= 0
        fraction: telemetry && telemetry.diskPercent >= 0
                  ? telemetry.diskPercent / 100 : -1
        valueText: telemetry && telemetry.diskTotalBytes > 0
                   ? meters.size(telemetry.diskUsedBytes) + " / "
                     + meters.size(telemetry.diskTotalBytes)
                   : ""
        caption: meters.detailed && telemetry
                 && telemetry.diskFreeBytes >= 0
                 ? telemetry.diskPercent.toFixed(1) + "% used · "
                   + meters.size(telemetry.diskFreeBytes) + " free · "
                   + telemetry.diskMountPoint
                 : ""
    }
}
