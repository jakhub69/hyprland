#!/usr/bin/env bash
# ============================================================
#  Domyślne aplikacje (MIME) dla Hyprlanda:
#    obrazy      -> Loupe
#    wideo       -> mpv
#    foldery     -> Nemo
#    archiwa     -> File Roller
#    tekst       -> GNOME Text Editor
#
#  Uruchom jako zwykły użytkownik:
#      ./scripts/set-defaults.sh
#
#  Wynik trafia do ~/.config/mimeapps.list (istniejące wpisy,
#  np. Discord, zostają nietknięte).
# ============================================================
set -uo pipefail

have() { command -v "$1" >/dev/null 2>&1; }

if ! have xdg-mime; then
    echo "Brak xdg-mime — doinstaluj xdg-utils." >&2
    exit 1
fi

set_default() {
    local app="$1"
    shift
    local mime
    for mime in "$@"; do
        [[ -n "$mime" ]] || continue
        xdg-mime default "$app" "$mime" 2>/dev/null || true
    done
}

desktop_mimes() {
    local file="$1"
    [[ -f "$file" ]] || return 0
    grep -m1 '^MimeType=' "$file" 2>/dev/null \
        | cut -d= -f2- \
        | tr ';' '\n' \
        | sed '/^$/d'
}

# --- obrazy: pełna lista typów obsługiwanych przez Loupe ---
if [[ -f /usr/share/applications/org.gnome.Loupe.desktop ]]; then
    mapfile -t image_mimes < <(desktop_mimes /usr/share/applications/org.gnome.Loupe.desktop)
    (( ${#image_mimes[@]} )) && set_default org.gnome.Loupe.desktop "${image_mimes[@]}"
fi

# --- wideo: tylko typy video/* z mpv (audio zostawiamy w spokoju) ---
if [[ -f /usr/share/applications/mpv.desktop ]]; then
    mapfile -t video_mimes < <(
        desktop_mimes /usr/share/applications/mpv.desktop | grep '^video/'
    )
    (( ${#video_mimes[@]} )) && set_default mpv.desktop "${video_mimes[@]}"
fi

# --- foldery: Nemo (także „pokaż w folderze” z przeglądarek) ---
set_default nemo.desktop inode/directory

# --- archiwa: File Roller ---
set_default org.gnome.FileRoller.desktop \
    application/zip \
    application/x-zip-compressed \
    application/x-tar \
    application/gzip \
    application/x-gzip \
    application/x-bzip2 \
    application/x-xz \
    application/zstd \
    application/x-lz4 \
    application/x-lzip \
    application/x-7z-compressed \
    application/x-rar \
    application/vnd.rar \
    application/x-compressed-tar \
    application/x-tarz

# --- tekst: GNOME Text Editor ---
set_default org.gnome.TextEditor.desktop text/plain text/markdown

echo "Domyślne aplikacje zapisane w ~/.config/mimeapps.list"