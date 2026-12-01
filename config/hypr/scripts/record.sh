#!/usr/bin/env bash
# Nagrywanie ekranu: pierwsze wywołanie startuje, drugie zatrzymuje.
#
# Monitor: ten, który ma focus w chwili startu (DP-1/DP-2).
# Audio:   monitor domyślnego sinka (dźwięk systemowy), BEZ mikrofonu.
set -euo pipefail

dir="$HOME/Videos/Screencasts"
mkdir -p "$dir"

runtime="${XDG_RUNTIME_DIR:-/tmp}"
pidfile="$runtime/wf-recorder.pid"
filefile="$pidfile.file"

# --- stop ---
if [[ -f "$pidfile" ]] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
    kill -INT "$(cat "$pidfile")" 2>/dev/null || true
    rm -f "$pidfile"
    notify-send -a "Nagrywanie" "Nagranie zapisane" "$(cat "$filefile" 2>/dev/null || echo "$dir")"
    rm -f "$filefile"
    exit 0
fi

# --- start ---
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"
log="$runtime/wf-recorder.log"

# Monitor ze skupieniem w momencie startu — późniejsza zmiana focusu
# NIE przełącza nagrywanego ekranu.
mon="$(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused == true) | .name' | head -1 || true)"
if [[ -z "$mon" ]]; then
    mon="$(hyprctl monitors -j 2>/dev/null | jq -r '.[0].name' | head -1 || true)"
fi
out_args=()
[[ -n "$mon" ]] && out_args=(-o "$mon")

# Dźwięk systemowy: monitor domyślnego wyjścia, nie mikrofon.
sink="$(pactl get-default-sink 2>/dev/null || true)"
audio_dev=""
if [[ -n "$sink" ]]; then
    candidate="${sink}.monitor"
    if pactl list short sources 2>/dev/null | awk '{print $2}' | grep -qx "$candidate"; then
        audio_dev="$candidate"
    fi
fi
audio_args=()
[[ -n "$audio_dev" ]] && audio_args=(--audio="$audio_dev")

wf-recorder "${out_args[@]}" "${audio_args[@]}" -r 60 -f "$file" >"$log" 2>&1 &
pid=$!
sleep 1
used_audio=1

# Jeśli audio nie wystartowało — spróbuj bez dźwięku (nigdy z mikrofonem).
if ! kill -0 "$pid" 2>/dev/null; then
    wf-recorder "${out_args[@]}" -r 60 -f "$file" >>"$log" 2>&1 &
    pid=$!
    used_audio=0
    sleep 1
fi

if ! kill -0 "$pid" 2>/dev/null; then
    notify-send -a "Nagrywanie" "Nie udało się rozpocząć nagrywania" "szczegóły: $log"
    exit 1
fi

echo "$pid" > "$pidfile"
echo "$file" > "$filefile"

if (( used_audio )); then
    audio_label="dźwięk systemowy (bez mikrofonu)"
else
    audio_label="bez dźwięku"
fi
notify-send -a "Nagrywanie" "Nagrywanie rozpoczęte" "Monitor: ${mon:-domyślny}
Audio: ${audio_label}
$file"
