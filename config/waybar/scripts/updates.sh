#!/usr/bin/env bash
# Dostępne aktualizacje z oficjalnych repozytoriów Archa.
# checkupdates (pacman-contrib) jest lepszy, bo nie wymaga -Sy,
# ale gdy go nie ma, używamy pacman -Qu.
set -uo pipefail

pkgs=()
if command -v checkupdates >/dev/null 2>&1; then
    mapfile -t pkgs < <(checkupdates 2>/dev/null)
else
    mapfile -t pkgs < <(pacman -Qu 2>/dev/null)
fi

count=${#pkgs[@]}

if (( count == 0 )); then
    jq -cn '{text:"", tooltip:"Brak aktualizacji", class:"updated"}'
    exit 0
fi

tooltip=$(printf '%s\n' "${pkgs[@]}" | head -n 25)
jq -cn --arg n "$count" --arg t "$tooltip" \
    '{text:$n, tooltip:$t, class:"has-updates"}'