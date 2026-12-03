#!/usr/bin/env bash
# ============================================================
#  Centrum powiadomień (Dunst) w wofi
#
#  Pokazuje historię powiadomień i pozwala:
#    - wstrzymać/wznowić powiadomienia,
#    - wyczyścić historię,
#    - zamknąć aktywne powiadomienia,
#    - skopiować treść wybranego wpisu do schowka.
# ============================================================
set -uo pipefail

notify() { notify-send -a "Powiadomienia" "$1" "${2:-}" >/dev/null 2>&1 || true; }

paused="$(dunstctl is-paused 2>/dev/null || echo false)"
if [[ "$paused" == "true" ]]; then
    toggle_label="Wznów powiadomienia"
else
    toggle_label="Wstrzymaj powiadomienia"
fi

entries="$(dunstctl history 2>/dev/null | jq -r '
    .data[][]
    | [
        (.appname.data // "?"),
        (.summary.data // ""),
        ((.body.data // "") | gsub("[\r\n\t]+"; " ") | .[0:180])
      ]
    | @tsv
' 2>/dev/null | sed 's/\t/  ·  /g' || true)"

menu="$(
    printf '%s\n' "$toggle_label" "Pokaż ostatnie" "Wyczyść historię" "Zamknij wszystkie"
    [[ -n "$entries" ]] && printf '%s\n' "$entries"
)"

choice="$(printf '%s\n' "$menu" | wofi --dmenu --prompt "powiadomienia" \
    --width 760 --height 460 --cache-file /dev/null --insensitive)" || exit 0

[[ -n "${choice:-}" ]] || exit 0

case "$choice" in
    "Wstrzymaj powiadomienia")
        dunstctl set-paused true 2>/dev/null || true
        notify "Powiadomienia wstrzymane"
        ;;
    "Wznów powiadomienia")
        dunstctl set-paused false 2>/dev/null || true
        notify "Powiadomienia wznowione"
        ;;
    "Pokaż ostatnie")
        dunstctl history-pop 2>/dev/null || true
        ;;
    "Wyczyść historię")
        dunstctl history-clear 2>/dev/null || true
        notify "Historia powiadomień wyczyszczona"
        ;;
    "Zamknij wszystkie")
        dunstctl close-all 2>/dev/null || true
        ;;
    *)
        printf '%s' "$choice" | wl-copy >/dev/null 2>&1 || true
        notify "Skopiowano powiadomienie" "$(printf '%s' "$choice" | cut -c1-120)"
        ;;
esac
