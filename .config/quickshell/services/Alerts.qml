// Problems worth showing on the desktop: failed systemd units, a nearly full disk and backups that
// stopped running. `items` is empty when all is well. Checked every minute.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int diskLimit: 90   // %
    property int backupLimit: 24 // hours since the backup timer last ran

    readonly property string backupTimer: LocalSettings.values.backupTimer ?? ""
    property var failedUnits: []
    property string backupProblem: ""

    readonly property int diskPercent: Resources.diskTotal > 0
        ? Math.round(100 * Resources.diskUsed / Resources.diskTotal) : 0

    readonly property var items: {
        const found = [];
        if (backupProblem)
            found.push(backupProblem);
        if (diskPercent >= diskLimit)
            found.push(`Disco al ${diskPercent} %`);
        for (const unit of failedUnits.slice(0, 3))
            found.push(`Ha fallado ${unit.replace(/\.service$/, "")}`);
        if (failedUnits.length > 3)
            found.push(`y ${failedUnits.length - 3} servicios más`);
        return found;
    }

    onBackupTimerChanged: check.running = true

    Process {
        id: check
        command: ["sh", Quickshell.shellPath("scripts/alerts.sh"), root.backupTimer]
        stdout: StdioCollector {
            onStreamFinished: {
                const units = [];
                let backup = "";
                for (const line of text.trim().split("\n")) {
                    const [kind, a, b] = line.split(" ");
                    if (kind === "failed") {
                        units.push(a);
                    } else if (kind === "backup") {
                        const hours = Math.floor((Date.now() / 1000 - Number(b)) / 3600);
                        if (a !== "active")
                            backup = "Copias de seguridad desactivadas";
                        else if (Number(b) === 0)
                            backup = "No consta ninguna copia de seguridad";
                        else if (hours >= root.backupLimit)
                            backup = hours < 48 ? `Sin copias de seguridad desde hace ${hours} h`
                                : `Sin copias de seguridad desde hace ${Math.floor(hours / 24)} días`;
                    }
                }
                root.failedUnits = units;
                root.backupProblem = backup;
            }
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: check.running = true
    }
}
