#!/usr/bin/env bash
# ============================================================
#  Bookmarks GTK/Nemo: Obrazy, Pobrane, Wideo, Dokumenty, Muzyka
#
#  Używa katalogów XDG (xdg-user-dirs), więc działa także po
#  zmianie nazw folderów. Wynik trafia do:
#      ~/.config/gtk-3.0/bookmarks
# ============================================================
set -euo pipefail

conf="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-3.0"
file="$conf/bookmarks"

resolve() {
    local key="$1" fallback="$2" dir
    if command -v xdg-user-dir >/dev/null 2>&1; then
        dir="$(xdg-user-dir "$key" 2>/dev/null || true)"
        if [[ -n "$dir" && "$dir" != "$HOME" ]]; then
            printf '%s\n' "$dir"
            return
        fi
    fi
    printf '%s\n' "$HOME/$fallback"
}

pictures="$(resolve PICTURES Obrazy)"
downloads="$(resolve DOWNLOAD Pobrane)"
videos="$(resolve VIDEOS Wideo)"
documents="$(resolve DOCUMENTS Dokumenty)"
music="$(resolve MUSIC Muzyka)"

mkdir -p "$conf" "$pictures" "$downloads" "$videos" "$documents" "$music"

{
    printf 'file://%s Obrazy\n' "$pictures"
    printf 'file://%s Pobrane\n' "$downloads"
    printf 'file://%s Wideo\n' "$videos"
    printf 'file://%s Dokumenty\n' "$documents"
    printf 'file://%s Muzyka\n' "$music"
} >"$file"

echo "Bookmarks Nemo zapisane w $file"
