#!/usr/bin/env bash
# Zrzuty ekranu: output | monitor | region | window | region-edit | window-edit | ocr | hypr
# Zapis do ~/Pictures/Screenshots, kopiowanie do schowka, dźwięk i powiadomienie.
# Tryby *-edit otwierają dodatkowo swappy (podgląd + adnotacje).
# Tryb ocr rozpoznaje tekst z zaznaczonego obszaru i kopiuje go do schowka.
# Tryb hypr uruchamia hyprscreenshot (adnotacje + OCR tekstu w zaznaczeniu),
# a gdy binarka jest niedostępna albo zawiedzie — wraca do region-edit/swappy.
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

# Lista języków OCR z OCR_LANG (domyślnie pol+eng), ograniczona do tych,
# które faktycznie ma tesseract. Pusty wynik = OCR niedostępne.
ocr_languages() {
    command -v tesseract >/dev/null 2>&1 || return 1

    local want="${OCR_LANG:-pol+eng}" available lang
    local -a wanted keep=()

    available="$(tesseract --list-langs 2>/dev/null || true)"
    IFS='+' read -r -a wanted <<< "$want"

    for lang in "${wanted[@]}"; do
        [[ -n "$lang" ]] || continue
        if grep -qx -- "$lang" <<< "$available"; then
            keep+=("$lang")
        fi
    done

    if (( ${#keep[@]} == 0 )); then
        grep -qx -- eng <<< "$available" || return 1
        keep=(eng)
    fi

    (IFS='+'; printf '%s' "${keep[*]}")
}

# hyprscreenshot: zaznaczanie, adnotacje i podgląd OCR tekstu w zaznaczeniu.
# OCR włącza się przez --ocr LANG; bez tesseract binarka działa bez OCR.
shot_hypr() {
    local hs
    hs="$HOME/.local/bin/hyprscreenshot"
    if [[ ! -x "$hs" ]]; then
        hs="$(command -v hyprscreenshot 2>/dev/null || true)"
    fi
    [[ -n "${hs:-}" ]] || return 1

    local -a args=(-n -o "$HOME/Pictures/Screenshots")
    local langs

    if langs="$(ocr_languages)" && [[ -n "$langs" ]]; then
        args+=(--ocr "$langs")
    else
        notify-send -a "Screenshot" "OCR wyłączone" \
            "Brak tesseract lub danych językowych — hyprscreenshot działa bez OCR." \
            >/dev/null 2>&1 || true
    fi

    "$hs" "${args[@]}"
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

    langs="$(ocr_languages || true)"
    [[ -n "$langs" ]] || langs="eng"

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
    hypr)
        if shot_hypr; then
            exit 0
        fi
        # Binarka nieobecna albo zawiodła (np. segfault) — stary przepływ swappy.
        mode="region-edit"
        shot_region || exit 0
        ;;
    *)
        echo "użycie: $0 {output|monitor|region|window|region-edit|window-edit|ocr|hypr}" >&2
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
