#!/usr/bin/env bash
# Menu zasilania: blokada / wylogowanie / uśpienie / restart / wyłączenie.
set -euo pipefail

lock="$(printf '\uf023')"
logout="$(printf '\uf2f5')"
sleep_icon="$(printf '\uf186')"
reboot="$(printf '\uf2f1')"
power="$(printf '\uf011')"

choice="$({
    printf '%s  Zablokuj\n'          "$lock"
    printf '%s  Wyloguj\n'           "$logout"
    printf '%s  Uśpij\n'             "$sleep_icon"
    printf '%s  Uruchom ponownie\n'  "$reboot"
    printf '%s  Wyłącz\n'            "$power"
} | wofi --dmenu --prompt "zasilanie" --width 380 --height 320 --cache-file /dev/null)" || exit 0

[[ -z "${choice:-}" ]] && exit 0

confirm() {
    local answer
    answer="$(printf 'Nie\nTak\n' | wofi --dmenu --prompt "$1" --width 260 --height 150 --cache-file /dev/null)" || exit 0
    [[ "$answer" == "Tak" ]]
}

case "$choice" in
    *Zablokuj)
        exec hyprlock
        ;;
    *Wyloguj)
        exec hyprctl dispatch 'hl.dsp.exit()'
        ;;
    *Uśpij)
        exec systemctl suspend
        ;;
    *"Uruchom ponownie")
        confirm "zrestartować?" && exec systemctl reboot
        ;;
    *Wyłącz)
        confirm "wyłączyć?" && exec systemctl poweroff
        ;;
esac
