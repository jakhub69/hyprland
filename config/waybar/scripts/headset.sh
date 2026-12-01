#!/usr/bin/env bash
# ============================================================
#  Waybar: bateria bezprzewodowego headsetu (headsetcontrol)
#
#  Wyjście JSON dla Waybar (return-type: json):
#    text      — ikona + procent
#    tooltip   — nazwa urządzenia, stan, procent
#    class     — charging / full / discharging / low
#
#  Gdy headset jest wyłączony/rozłączony, skrypt nic nie wypisuje,
#  a moduł znika dzięki hide-empty-text.
# ============================================================
set -uo pipefail

command -v headsetcontrol >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0

json="$(headsetcontrol -b -o json 2>/dev/null)" || exit 0
[[ -n "$json" ]] || exit 0

IFS=$'\t' read -r device status level < <(
    jq -r '
        .devices[0] as $d
        | select($d != null and $d.battery != null)
        | [
            ($d.device // "headset"),
            ($d.battery.status // "BATTERY_UNAVAILABLE"),
            ($d.battery.level // -1)
          ]
        | @tsv
    ' <<<"$json" 2>/dev/null
)

[[ -n "${device:-}" ]] || exit 0
[[ "$level" =~ ^[0-9]+$ ]] || exit 0

case "$status" in
    BATTERY_CHARGING)
        state="charging"; state_pl="Ładowanie"
        ;;
    BATTERY_FULL)
        state="full"; state_pl="Naładowana"
        ;;
    BATTERY_AVAILABLE)
        if (( level >= 100 )); then
            state="full"; state_pl="Naładowana"
        else
            state="discharging"; state_pl="Rozładowywanie"
        fi
        ;;
    *)
        # brak odczytu / nieznany status — schowaj moduł
        exit 0
        ;;
esac

# Czerwony akcent przy niskim poziomie (tylko rozładowywanie)
if [[ "$state" == "discharging" ]] && (( level <= 15 )); then
    state="low"
fi

# Słuchawki + podpis SŁUCH — nie wygląda jak suwak głośności.
icon=$'\uf025'                          # headphones
text="$icon SŁUCH ${level}%"
[[ "$state" == "charging" ]] && text=$'\uf0e7 '"$text"

# Powiadomienia przy niskim poziomie: progi 30 / 20 / 10 / 5%.
# State trzyma ostatnio zgłoszony próg, żeby nie spamować co 30 s.
STATE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/hypr"
STATE="$STATE_DIR/headset-battery"
LOCK="$STATE_DIR/headset-battery.lock"
mkdir -p "$STATE_DIR"

if [[ "$state" == "charging" || "$state" == "full" ]] || (( level > 30 )); then
    (
        flock -x 9
        printf '0' > "$STATE"
    ) 9>"$LOCK"
elif [[ "$state" == "discharging" || "$state" == "low" ]]; then
    bucket=0
    for t in 5 10 20 30; do
        if (( level <= t )); then
            bucket=$t
            break
        fi
    done

    (
        flock -x 9
        last="$(cat "$STATE" 2>/dev/null || true)"
        [[ "$last" =~ ^[0-9]+$ ]] || last=0

        if (( bucket != last )); then
            printf '%s' "$bucket" > "$STATE"
            notify-send -a "Headset" -u normal -i audio-headset \
                -h string:x-dunst-stack-tag:headset-battery \
                "Niski poziom baterii" "$device: ${level}% — ${state_pl}" \
                2>/dev/null || true
        fi
    ) 9>"$LOCK"
fi

tooltip="$(printf '%s\r%s\r%s%%' "$device" "$state_pl" "$level")"

jq -cn \
    --arg text "$text" \
    --arg tooltip "$tooltip" \
    --arg class "$state" \
    --argjson percentage "$level" \
    '{text: $text, tooltip: $tooltip, class: $class, percentage: $percentage}'