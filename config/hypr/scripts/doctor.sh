#!/usr/bin/env bash
# doctor.sh — szybka diagnoza setupu Hyprlanda.
set -uo pipefail

fail=0
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31m✗\033[0m %s\n' "$*"; fail=$((fail + 1)); }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
section() { printf '\n\033[1m%s\033[0m\n' "$*"; }

section "Hyprland"
if command -v hyprctl >/dev/null 2>&1 && hyprctl version >/dev/null 2>&1; then
    ok "sesja działa: $(hyprctl version | head -1)"
    if [[ -n "$(hyprctl configerrors 2>/dev/null)" ]]; then
        bad "są błędy konfiguracji:"
        hyprctl configerrors | sed 's/^/      /'
    else
        ok "brak błędów konfiguracji"
    fi
else
    bad "brak działającej sesji Hyprland (uruchom doctor.sh w Hyprlandzie)"
fi

section "Monitory"
if command -v hyprctl >/dev/null 2>&1 && hyprctl monitors -j >/dev/null 2>&1; then
    for m in DP-1 DP-2; do
        if hyprctl monitors -j | jq -e --arg m "$m" '.[] | select(.name == $m)' >/dev/null 2>&1; then
            info="$(hyprctl monitors -j | jq -r --arg m "$m" '.[] | select(.name == $m) | "\(.width)x\(.height)@\(.refreshRate)"')"
            ok "$m: $info"
        else
            warn "$m nieaktywny"
        fi
    done
else
    warn "nie mogę odczytać monitorów"
fi

section "Procesy"
for p in waybar hyprpaper dunst hypridle hyprsunset swayosd-server; do
    if pgrep -x "$p" >/dev/null 2>&1; then
        ok "$p"
    else
        bad "$p nie działa"
    fi
done
if pgrep -f 'wl-paste.*cliphist' >/dev/null 2>&1; then
    ok "cliphist – watchery"
else
    bad "cliphist – brak watcherów"
fi
if command -v nwg-dock-hyprland >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/nwg-dock-hyprland" ]]; then
    ok "nwg-dock-hyprland — binarka"
else
    bad "brak nwg-dock-hyprland"
fi
if pgrep -f '[n]wg-dock-hyprland' >/dev/null 2>&1; then
    ok "nwg-dock-hyprland — proces"
else
    bad "nwg-dock-hyprland nie działa"
fi

section "Komendy"
missing=0
for c in Hyprland hyprctl waybar hyprpaper hyprlock hypridle hyprsunset \
         hyprshutdown hyprpicker cliphist wofi dunst grim slurp \
         wf-recorder swappy swayosd-client pavucontrol nm-connection-editor ddcutil \
         kitty fish notify-send; do
    if ! command -v "$c" >/dev/null 2>&1; then
        bad "brak: $c"
        missing=1
    fi
done
(( missing == 0 )) && ok "wszystkie podstawowe komendy dostępne"

section "Czcionka"
if fc-match -f '%{family}' "JetBrainsMono Nerd Font" | grep -qi "JetBrainsMono Nerd Font"; then
    ok "JetBrainsMono Nerd Font"
else
    bad "brak czcionki JetBrainsMono Nerd Font"
fi

section "Portale"
for s in xdg-desktop-portal xdg-desktop-portal-hyprland; do
    if systemctl --user is-active --quiet "$s"; then
        ok "$s"
    else
        warn "$s nieaktywny (uruchomi się przy pierwszym żądaniu)"
    fi
done

section "DDC/CI"
if command -v ddcutil >/dev/null 2>&1 && ddcutil detect --brief 2>/dev/null | grep "Display" >/dev/null 2>&1; then
    ok "ddcutil widzi monitory"
else
    warn "ddcutil nie wykrył monitorów"
fi

printf '\n'
if (( fail > 0 )); then
    printf '\033[31m%d problem(ów)\033[0m\n' "$fail"
    exit 1
fi
printf '\033[32mWszystko wygląda dobrze.\033[0m\n'
