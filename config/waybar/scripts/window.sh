#!/usr/bin/env bash
# ============================================================
#  Waybar: nazwa okna z focusem na monitorze, na którym jest pasek.
#
#  Waybar przekazuje nazwę wyjścia w WAYBAR_OUTPUT_NAME. Dzięki
#  temu jeden proces Waybara może pokazywać różne tytuły na DP-1
#  i DP-2. Gdy monitor nie ma okien, pokazujemy "~".
# ============================================================
set -uo pipefail

mon="${WAYBAR_OUTPUT_NAME:-}"

if [[ -n "$mon" ]]; then
    mon_id="$(hyprctl monitors -j 2>/dev/null \
        | jq -r --arg m "$mon" '.[] | select(.name == $m) | .id' \
        | head -1 || true)"
else
    # Poza Waybarem (np. ręczny test): monitor z focusem.
    mon_id="$(hyprctl monitors -j 2>/dev/null \
        | jq -r '.[] | select(.focused == true) | .id' \
        | head -1 || true)"
fi

title=""
if [[ -n "${mon_id:-}" ]]; then
    title="$(hyprctl clients -j 2>/dev/null | jq -r --argjson id "$mon_id" '
        [ .[] | select(.monitor == $id and .mapped == true and .hidden == false) ]
        | sort_by(.focusHistoryID)
        | .[0].title // empty
    ' | head -1 || true)"
fi

# Tytuł może mieć entery/taby — spłaszcz do jednej linii.
title="$(printf '%s' "$title" | tr -s '[:space:]' ' ' | sed 's/^ //; s/ $//')"
[[ -n "$title" ]] || title="~"

printf '%s\n' "$title"
