#!/usr/bin/env bash
# ============================================================
#  Command palette (wofi)
#
#  Domyślnie pokazuje listę akcji. Można też wpisać prefiks:
#    = 2+2*7      kalkulator (wynik do schowka)
#    ? hyprland   wyszukiwanie w sieci
#    / nazwa      wyszukiwanie plików w $HOME
#    > komenda    uruchomienie komendy
#    : smiech     emoji (wtype albo schowek)
#    @            historia schowka
#    #            lista okien
#    !            OCR zaznaczonego obszaru
#
#  Pusty wpis + Enter, albo wybór z listy, otwiera daną akcję.
# ============================================================
set -uo pipefail

scripts="$HOME/.config/hypr/scripts"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/hypr"
mkdir -p "$cache_dir"

wofi_args=(--dmenu --width 760 --height 460 --cache-file /dev/null --insensitive)
notify() { notify-send -a "Palette" "$1" "${2:-}" >/dev/null 2>&1 || true; }
copy()   { printf '%s' "$1" | wl-copy >/dev/null 2>&1 || true; }
ask()    { wofi "${wofi_args[@]}" --prompt "$1"; }

# ------------------------------------------------------------
#  Tryby
# ------------------------------------------------------------
calc() {
    local expr="${1#=}" safe out
    expr="${expr# }"

    # Tylko cyfry i operatory — żadnego eval.
    safe="$(printf '%s' "$expr" | tr -d '[:space:]' | grep -E '^[0-9.()+*/%^-]+$' || true)"
    [[ -n "$safe" ]] || { notify "Kalkulator" "Niedozwolone wyrażenie"; return; }

    if command -v qalc >/dev/null 2>&1; then
        out="$(qalc -t "$expr" 2>/dev/null)" || out=""
    elif command -v bc >/dev/null 2>&1; then
        out="$(printf 'scale=6; %s\n' "$expr" | bc -l 2>/dev/null)" || out=""
    else
        out="$(awk "BEGIN { printf \"%.10g\", ($safe) }" 2>/dev/null)" || out=""
    fi

    [[ -n "$out" ]] || { notify "Kalkulator" "Nie umiem policzyć: $expr"; return; }
    copy "$out"
    notify "Kalkulator" "$expr = $out"
}

web() {
    local q="${1#?}" url
    q="${q# }"
    [[ -n "$q" ]] || q="$(ask "szukaj w sieci")" || return
    [[ -n "${q:-}" && "$q" != "?" ]] || return
    url="https://duckduckgo.com/?q=$(printf '%s' "$q" | jq -sRr @uri)"
    xdg-open "$url" >/dev/null 2>&1 &
}

files() {
    local q="${1#/}" list choice
    q="${q# }"
    [[ -n "$q" ]] || q="$(ask "szukaj plików")" || return
    [[ -n "${q:-}" ]] || return

    if command -v fd >/dev/null 2>&1; then
        list="$(fd --type f --hidden --follow --fixed-strings \
            --exclude .git --exclude .cache --exclude 'Trash' \
            "$q" "$HOME" 2>/dev/null | head -n 300)"
    else
        list="$(find "$HOME" -type f -iname "*${q}*" 2>/dev/null | head -n 300)"
    fi

    [[ -n "$list" ]] || { notify "Pliki" "Brak wyników dla: $q"; return; }
    choice="$(printf '%s\n' "$list" | wofi "${wofi_args[@]}" --prompt "plik")" || return
    [[ -n "${choice:-}" ]] && xdg-open "$choice" >/dev/null 2>&1 &
}

run_command() {
    local cmd="${1#>}"
    cmd="${cmd# }"
    [[ -n "$cmd" ]] || cmd="$(ask "uruchom komendę")" || return
    [[ -n "${cmd:-}" ]] || return
    setsid sh -c "$cmd" >/dev/null 2>&1 &
}

emoji() {
    local q="${1#:}" file="$scripts/emoji.txt" pick char
    q="${q# }"
    [[ -f "$file" ]] || { notify "Emoji" "Brak pliku $file"; return; }

    if [[ -n "$q" ]]; then
        pick="$(grep -i -- "$q" "$file" | wofi "${wofi_args[@]}" --prompt "emoji")" || return
    else
        pick="$(wofi "${wofi_args[@]}" --prompt "emoji" < "$file")" || return
    fi

    [[ -n "${pick:-}" ]] || return
    char="${pick%% *}"

    if command -v wtype >/dev/null 2>&1; then
        wtype "$char" 2>/dev/null || copy "$char"
    else
        copy "$char"
        notify "Emoji" "Skopiowano do schowka: $char"
    fi
}

windows() {
    local line addr
    line="$(hyprctl clients -j 2>/dev/null \
        | jq -r '.[] | "\(.address)\t\(.class) — \(.title)"' \
        | wofi "${wofi_args[@]}" --prompt "okno")" || return
    [[ -n "${line:-}" ]] || return
    addr="${line%%$'\t'*}"
    hyprctl dispatch focuswindow "address:$addr" >/dev/null 2>&1 || true
}

# ------------------------------------------------------------
#  Menu
# ------------------------------------------------------------
choice="$({
    printf '%s\n' \
        "Aplikacje" \
        "Pliki…                ( / )" \
        "Kalkulator…           ( = )" \
        "Szukaj w sieci…       ( ? )" \
        "Emoji…                ( : )" \
        "Schowek…              ( @ )" \
        "Okna…                 ( # )" \
        "OCR ze zrzutu…        ( ! )" \
        "Zrzut obszaru" \
        "Nagrywanie" \
        "Kalendarz" \
        "Pogoda" \
        "Powiadomienia" \
        "Tapeta" \
        "Zasilanie"
} | wofi "${wofi_args[@]}" --prompt "›" --exec-search)" || exit 0

[[ -n "${choice:-}" ]] || exit 0

case "$choice" in
    "Aplikacje")
        exec wofi --show drun --prompt "aplikacje" --width 720 --height 520 --cache-file /dev/null
        ;;
    "Pliki…"*)        files ;;
    "Kalkulator…"*)   expr="$(ask "= wyrażenie")" || exit 0; calc "=$expr" ;;
    "Szukaj w sieci…"*) q="$(ask "szukaj w sieci")" || exit 0; [[ -n "$q" ]] && web "?$q" ;;
    "Emoji…"*)        emoji ;;
    "Schowek…"*)      exec "$scripts/clipboard.sh" ;;
    "Okna…"*)         windows ;;
    "OCR ze zrzutu…"*) exec "$scripts/screenshot.sh" ocr ;;
    "Zrzut obszaru")  exec "$scripts/screenshot.sh" region ;;
    "Nagrywanie")     exec "$scripts/record.sh" ;;
    "Kalendarz")      exec "$scripts/calendar.sh" ;;
    "Pogoda")         exec "$HOME/.config/waybar/scripts/weather.sh" full ;;
    "Powiadomienia")  exec "$scripts/notifications-center.sh" ;;
    "Tapeta")         exec "$scripts/wallpaper.sh" menu ;;
    "Zasilanie")      exec "$scripts/power.sh" ;;
    =*)               calc "$choice" ;;
    \?*)              web "$choice" ;;
    /*)               files "$choice" ;;
    \>*)              run_command "$choice" ;;
    :*)               emoji "$choice" ;;
    @*)               exec "$scripts/clipboard.sh" ;;
    \#*)              windows ;;
    \!*)              exec "$scripts/screenshot.sh" ocr ;;
    *)
        exec wofi --show drun --prompt "aplikacje" --search "$choice" --width 720 --height 520 --cache-file /dev/null
        ;;
esac
