#!/usr/bin/env bash
# ============================================================
#  Dock — nwg-dock-hyprland (autohide przy dolnej krawędzi)
#
#  Uruchamiany z autostartu Hyprlanda:
#      dock.sh
#  Przełączanie widoczności (SUPER + D):
#      dock.sh toggle
#
#  Fedora: instalator buduje 0.4.11 do ~/.local/bin (wersja z COPR
#  to 0.3.2, która nie obsługuje IPC Hyprlanda 0.57 / Lua).
#  Arch: pakiet nwg-dock-hyprland 0.4.x z extra.
# ============================================================
set -uo pipefail

DOCK_BIN="$HOME/.local/bin/nwg-dock-hyprland"
if [[ ! -x "$DOCK_BIN" ]]; then
    DOCK_BIN="$(command -v nwg-dock-hyprland 2>/dev/null || true)"
fi

if [[ -z "${DOCK_BIN:-}" ]]; then
    notify-send -a "dock" "Brak nwg-dock-hyprland" \
        "Uruchom install.sh / install-arch.sh, aby zainstalować dock." 2>/dev/null || true
    exit 0
fi

dock_args=(
    -d                       # auto-hide: wysuwa się po najechaniu na krawędź
    -p bottom                # dolna krawędź
    -a center                # wyśrodkowany
    -i 40                    # rozmiar ikon
    -mb 6                    # odstęp od krawędzi ekranu
    -l overlay               # nad oknami
    -hl overlay              # hotspot nad oknami
    -w 10                    # 10 workspace'ów (1–10)
    -c "$HOME/.config/hypr/scripts/launcher.sh"
)

if [[ "${1:-}" == "toggle" ]]; then
    # Działająca instancja: ponowne uruchomienie bez argumentów wysyła
    # SIGRTMIN+1 i przełącza widoczność (patrz --help nwg-dock-hyprland).
    if pgrep -f '[n]wg-dock-hyprland' >/dev/null 2>&1; then
        "$DOCK_BIN" >/dev/null 2>&1 || true
    else
        setsid "$DOCK_BIN" "${dock_args[@]}" >/dev/null 2>&1 &
    fi
    exit 0
fi

exec "$DOCK_BIN" "${dock_args[@]}"
