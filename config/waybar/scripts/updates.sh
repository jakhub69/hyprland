#!/usr/bin/env bash
# Dostępne aktualizacje z oficjalnych repozytoriów Archa.
# Najpierw próbuje checkupdates (pacman-contrib). Jeśli go nie ma,
# robi to samo ręcznie: świeża baza sync w katalogu tymczasowym
# (fakeroot + symlink do lokalnej bazy), bez ruszania systemowej bazy.
set -uo pipefail

pkgs=()

if command -v checkupdates >/dev/null 2>&1; then
    mapfile -t pkgs < <(checkupdates 2>/dev/null)
elif command -v fakeroot >/dev/null 2>&1 && command -v pacman >/dev/null 2>&1; then
    dbdir="${XDG_CACHE_HOME:-$HOME/.cache}/waybar-updates-db"
    dbpath="$(pacman-conf DBPath 2>/dev/null || echo /var/lib/pacman/)"

    mkdir -p "$dbdir"
    rm -f "$dbdir/db.lck"
    ln -sfn "${dbpath%/}/local" "$dbdir/local"

    # Sync tylko do tymczasowej bazy; systemowa /var/lib/pacman zostaje nietknięta.
    fakeroot -- pacman -Sy --disable-sandbox-filesystem \
        --dbpath "$dbdir" --logfile /dev/null >/dev/null 2>&1 || true

    mapfile -t pkgs < <(pacman -Qu --dbpath "$dbdir" 2>/dev/null)
else
    # Ostateczny fallback: systemowa, potencjalnie nieświeża baza.
    mapfile -t pkgs < <(pacman -Qu 2>/dev/null)
fi

count=${#pkgs[@]}

# Tryb tekstowy dla on-click: świeża lista pakietów zamiast JSON.
if [[ "${1:-}" == "list" ]]; then
    if (( count == 0 )); then
        echo "Brak aktualizacji"
    else
        printf '%s\n' "${pkgs[@]}"
    fi
    exit 0
fi

if (( count == 0 )); then
    jq -cn '{text:"", tooltip:"Brak aktualizacji", class:"updated"}'
    exit 0
fi

tooltip=$(printf '%s\n' "${pkgs[@]}" | head -n 25)
jq -cn --arg n "$count" --arg t "$tooltip" \
    '{text:$n, tooltip:$t, class:"has-updates"}'