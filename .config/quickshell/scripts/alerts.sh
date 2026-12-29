#!/bin/sh
# What services/Alerts.qml checks every minute. Prints:
#   failed <unit>                      one line per failed system or user unit
#   backup <state> <last run, epoch>   for the timer given as $1, if any; 0 = never ran
export LC_ALL=C

for scope in --system --user; do
    systemctl "$scope" list-units --failed --plain --no-legend --no-pager | while read -r unit _; do
        echo "failed $unit"
    done
done

if [ -n "${1:-}" ]; then
    last=$(systemctl show "$1" --property=LastTriggerUSec --value)
    [ -n "$last" ] && last=$(date -d "$last" +%s 2>/dev/null)
    echo "backup $(systemctl is-active "$1") ${last:-0}"
fi
