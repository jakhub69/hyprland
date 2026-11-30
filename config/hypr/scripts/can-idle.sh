#!/usr/bin/env bash
# Warunek dla hypridle: exit 0 = można zgasić/zablokować,
# exit 1 = coś się dzieje (dźwięk gra albo jest pełnoekranowe okno).
set -uo pipefail

# 1. Odtwarzacz MPRIS zgłasza "Playing" (muzyka, wideo, radio)
if command -v playerctl >/dev/null 2>&1; then
    if playerctl -a status 2>/dev/null | grep -q "Playing"; then
        exit 1
    fi
fi

# 2. Aktywny mikrofon — rozmowa (Discord, Zoom, Teams)
if command -v pactl >/dev/null 2>&1; then
    if LC_ALL=C pactl list source-outputs 2>/dev/null | grep -q "Corked: no"; then
        exit 1
    fi
fi

# 2. Pełnoekranowe okno — wideo, gra, prezentacja
if command -v hyprctl >/dev/null 2>&1; then
    if hyprctl clients -j 2>/dev/null \
        | jq -e '.[] | select(.fullscreen > 0)' >/dev/null 2>&1; then
        exit 1
    fi
fi

exit 0
