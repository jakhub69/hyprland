#!/usr/bin/env bash
# Tapety z ~/Obrazy/tapety:
#   menu   — wybór z listy (wofi)
#   random — losowa (innna niż obecna)
#   init   — przywróć ostatnią / wylosuj przy starcie
#   daemon — init + rotacja co WALLPAPER_INTERVAL sekund (domyślnie 1800)
set -euo pipefail

dir="${WALLPAPER_DIR:-$HOME/Obrazy/tapety}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/hypr"
state="$cache/wallpaper"
interval="${WALLPAPER_INTERVAL:-1800}"

mkdir -p "$cache"

mapfile -t images < <(
    find "$dir" -maxdepth 1 -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
        2>/dev/null | sort
)

if (( ${#images[@]} == 0 )); then
    notify-send -a "Tapeta" "Brak tapet" "Folder: $dir" >/dev/null 2>&1 || true
    echo "brak obrazów w $dir" >&2
    exit 1
fi

wait_hyprpaper() {
    local i
    for i in {1..40}; do
        if hyprctl hyprpaper listactive >/dev/null 2>&1; then
            return 0
        fi
        sleep 0.25
    done
    return 1
}

set_wallpaper() {
    local path="$1"
    [[ -f "$path" ]] || return 1

    local monitors
    monitors="$(hyprctl monitors -j 2>/dev/null | jq -r '.[].name')"
    [[ -n "$monitors" ]] || return 1

    while IFS= read -r mon; do
        [[ -n "$mon" ]] || continue
        hyprctl hyprpaper wallpaper "$mon,$path" >/dev/null 2>&1 || true
    done <<< "$monitors"

    printf '%s\n' "$path" > "$state"
    notify-send -a "Tapeta" -i "$path" "Tapeta ustawiona" "$(basename "$path")" >/dev/null 2>&1 || true
}

random_wallpaper() {
    local current="" f
    local -a candidates=()

    [[ -f "$state" ]] && current="$(cat "$state")"
    for f in "${images[@]}"; do
        [[ "$f" == "$current" ]] && continue
        candidates+=("$f")
    done
    (( ${#candidates[@]} == 0 )) && candidates=("${images[@]}")

    set_wallpaper "${candidates[RANDOM % ${#candidates[@]}]}"
}

menu() {
    local choice f
    local -a labels=("Losowa tapeta")

    for f in "${images[@]}"; do
        labels+=("$(basename "$f")")
    done

    choice="$(printf '%s\n' "${labels[@]}" \
        | wofi --dmenu --prompt "tapeta" --width 620 --height 520 --cache-file /dev/null)" || exit 0

    [[ -z "$choice" ]] && exit 0

    if [[ "$choice" == "Losowa tapeta" ]]; then
        random_wallpaper
        return
    fi

    for f in "${images[@]}"; do
        if [[ "$(basename "$f")" == "$choice" ]]; then
            set_wallpaper "$f"
            return
        fi
    done
}

apply_last_or_random() {
    wait_hyprpaper || return 1
    if [[ -f "$state" && -f "$(cat "$state")" ]]; then
        set_wallpaper "$(cat "$state")"
    else
        random_wallpaper
    fi
}

case "${1:-menu}" in
    set)
        set_wallpaper "${2:?brak ścieżki}"
        ;;
    random)
        random_wallpaper
        ;;
    menu)
        menu
        ;;
    init)
        apply_last_or_random
        ;;
    daemon)
        apply_last_or_random
        while hyprctl version >/dev/null 2>&1; do
            sleep "$interval"
            random_wallpaper
        done
        ;;
    *)
        echo "użycie: $0 {menu|random|init|daemon|set <plik>}" >&2
        exit 1
        ;;
esac
