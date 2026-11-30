#!/usr/bin/env bash
# Nagrywanie ekranu: pierwsze wywołanie startuje, drugie zatrzymuje.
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

# przy dwóch monitorach trzeba wskazać output, inaczej wf-recorder pyta na stdin
mon="$(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused == true) | .name' | head -1 || true)"
out_args=()
[[ -n "$mon" ]] && out_args=(-o "$mon")

wf-recorder "${out_args[@]}" -r 60 --audio -f "$file" >"$log" 2>&1 &
pid=$!
sleep 1

# audio (PulseAudio/PipeWire) mogło nie wystartować — próbuj bez dźwięku
if ! kill -0 "$pid" 2>/dev/null; then
    wf-recorder "${out_args[@]}" -r 60 -f "$file" >>"$log" 2>&1 &
    pid=$!
    sleep 1
fi

if ! kill -0 "$pid" 2>/dev/null; then
    notify-send -a "Nagrywanie" "Nie udało się rozpocząć nagrywania" "szczegóły: $log"
    exit 1
fi

echo "$pid" > "$pidfile"
echo "$file" > "$filefile"
notify-send -a "Nagrywanie" "Nagrywanie rozpoczęte" "$file"
