#!/usr/bin/env bash
# Zrzuty ekranu: output | monitor | region | window | region-edit | window-edit | ocr
# Zapis do ~/Pictures/Screenshots, kopiowanie do schowka, dźwięk i powiadomienie.
# Tryby *-edit otwierają dodatkowo swappy (podgląd + adnotacje).
# Tryb ocr rozpoznaje tekst z zaznaczonego obszaru i kopiuje go do schowka.
set -euo pipefail

mode="${1:-region}"
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

notify() {
    notify-send -a "Screenshot" -i "$file" "$1" "${2:-$file}" >/dev/null 2>&1 || true
}

shot_output() {
    grim "$file"
}

shot_monitor() {
    local mon
    mon="$(hyprctl monitors -j | jq -r '.[] | select(.focused == true) | .name' | head -1)"
    [[ -n "$mon" ]] || return 1
    grim -o "$mon" "$file"
}

shot_region() {
    local geometry
    geometry="$(slurp)" || return 1
    grim -g "$geometry" "$file"
}

shot_window() {
    local geometry
    geometry="$(hyprctl activewindow -j \
        | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')"
    grim -g "$geometry" "$file"
}

shot_ocr() {
    command -v tesseract >/dev/null 2>&1 || {
        notify-send -a "Screenshot" "Brak tesseract" \
            "Zainstaluj tesseract + dane językowe (pol/eng)." >/dev/null 2>&1 || true
        return 1
    }

    local geometry tmp text langs
    geometry="$(slurp)" || return 1
    tmp="$(mktemp --suffix=.png)"

    if ! grim -g "$geometry" "$tmp"; then
        rm -f "$tmp"
        return 1
    fi

    langs="${OCR_LANG:-pol+eng}"
    if ! tesseract --list-langs 2>/dev/null | grep -qx "pol"; then
        langs="eng"
    fi

    text="$(tesseract "$tmp" stdout -l "$langs" 2>/dev/null || true)"
    rm -f "$tmp"

    if [[ -z "${text//[[:space:]]/}" ]]; then
        notify-send -a "Screenshot" "OCR" "Nie rozpoznano tekstu." >/dev/null 2>&1 || true
        return 0
    fi

    printf '%s' "$text" | wl-copy
    notify-send -a "Screenshot" "OCR — skopiowano tekst" \
        "$(printf '%s' "$text" | head -c 160)" >/dev/null 2>&1 || true
}

case "$mode" in
    output)      shot_output ;;
    monitor)     shot_monitor ;;
    region)      shot_region ;;
    window)      shot_window ;;
    region-edit) shot_region ;;
    window-edit) shot_window ;;
    ocr|region-ocr) shot_ocr; exit 0 ;;
    *)
        echo "użycie: $0 {output|monitor|region|window|region-edit|window-edit|ocr}" >&2
        exit 1
        ;;
esac || exit 0

# --- widoczny/„słyszalny” efekt ---
paplay /usr/share/sounds/freedesktop/stereo/screen-capture.oga >/dev/null 2>&1 &
wl-copy < "$file"
notify "Zrzut ekranu" "Skopiowano do schowka
$file"

# --- podgląd + adnotacje ---
case "$mode" in
    *-edit)
        if command -v swappy >/dev/null 2>&1; then
            exec swappy -f "$file"
        fi
        ;;
esac
