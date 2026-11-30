#!/usr/bin/env bash
# Przełącza filtr nocny hyprsunset (3500 K <-> brak filtra).
set -euo pipefail

state="${XDG_RUNTIME_DIR:-/tmp}/hyprsunset-night"

if [[ -f "$state" ]]; then
    hyprctl hyprsunset identity >/dev/null 2>&1 || true
    rm -f "$state"
    notify-send -a "hyprsunset" "Filtr nocny" "wyłączony"
else
    hyprctl hyprsunset temperature 3500 >/dev/null 2>&1 || true
    : > "$state"
    notify-send -a "hyprsunset" "Filtr nocny" "3500 K"
fi
