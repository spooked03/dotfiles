#!/bin/sh
# Start Noctalia with the graphical session; retire the old trial unit name.
set -eu

command -v noctalia >/dev/null 2>&1 || exit 0
systemctl --user show-environment >/dev/null 2>&1 || exit 0

systemctl --user daemon-reload
for unit in dms.service noctalia-trial.service; do
    if systemctl --user is-enabled --quiet "$unit" 2>/dev/null; then
        systemctl --user disable "$unit"
    fi
done
systemctl --user enable noctalia.service
