import QtQuick 2.15
import QtQuick.Window 2.15
import Viron.Storage 1.0

Window {
    width: 640
    height: 320
    visible: true
    title: "Viron Native Telemetry Test"

    SystemTelemetry {
        id: telemetry
        Component.onCompleted: {
            refresh()
            console.log("CPU model:", cpuModel)
            console.log("CPU:", cpuPercent)
            console.log("Memory used KB:", memUsedKb)
            console.log("Memory total KB:", memTotalKb)
        }
    }

    Timer {
        interval: 1500
        repeat: true
        running: true
        onTriggered: {
            telemetry.refresh()
            console.log("CPU:", telemetry.cpuPercent,
                        "Memory:", telemetry.memUsedKb,
                        "/", telemetry.memTotalKb)
        }
    }
}
