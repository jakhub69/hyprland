#!/usr/bin/env bash
# OSD na monitorze ze skupionym oknem (swayosd).
set -euo pipefail

mon=""
if command -v hyprctl >/dev/null 2>&1; then
    mon="$(hyprctl monitors -j 2>/dev/null \
        | jq -r '.[] | select(.focused == true) | .name' 2>/dev/null \
        | head -1 || true)"
fi

if [[ -n "$mon" ]]; then
    exec swayosd-client --monitor "$mon" "$@"
fi

exec swayosd-client "$@"
