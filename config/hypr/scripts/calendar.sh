#!/usr/bin/env bash
# Kalendarz: bieżący miesiąc + poprzedni/następny w wofi.
set -euo pipefail

today="$(date '+%A, %d %B %Y')"
calendar="$(cal -3 2>/dev/null || cal 2>/dev/null || true)"

{
    printf '%s\n\n' "$today"
    printf '%s\n' "$calendar"
} | wofi --dmenu --prompt "kalendarz" --width 760 --height 460 \
        --cache-file /dev/null --insensitive --hide-search --no-actions >/dev/null
