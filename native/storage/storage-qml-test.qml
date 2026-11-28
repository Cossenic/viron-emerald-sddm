import QtQuick 2.15
import Viron.Storage 1.0

Item {
    StorageVolumes {
        id: storage

        Component.onCompleted: {
            console.log("VIRON_STORAGE_QML_OK")
            console.log("Detected volumes:", volumes.length)

            for (var i = 0; i < volumes.length; ++i) {
                var v = volumes[i]
                console.log(
                    v.mountPoint,
                    v.filesystem,
                    v.usedBytes,
                    v.totalBytes,
                    v.usagePercent
                )
            }

            Qt.quit()
        }
    }
}
