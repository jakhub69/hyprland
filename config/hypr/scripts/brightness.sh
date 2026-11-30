#!/usr/bin/env bash
# Jasność obu monitorów przez DDC/CI (ddcutil) + wskaźnik w dunst.
# Użycie: brightness.sh up|down [krok]
set -euo pipefail

dir="${1:-up}"
step="${2:-5}"
last=""

for d in 1 2; do
    cur="$(ddcutil -d "$d" getvcp 10 --brief 2>/dev/null | awk '{print $4}')" || continue
    [[ -z "${cur:-}" ]] && continue

    if [[ "$dir" == "up" ]]; then
        new=$((cur + step))
    else
        new=$((cur - step))
    fi

    (( new < 0 ))   && new=0
    (( new > 100 )) && new=100

    ddcutil -d "$d" setvcp 10 "$new" >/dev/null 2>&1 || true
    last="$new"
done

if [[ -n "$last" ]] && command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Jasność" -i display-brightness-symbolic \
        -h string:x-canonical-private-synchronous:brightness \
        -h int:value:"$last" \
        "Jasność" "${last}%"
fi
