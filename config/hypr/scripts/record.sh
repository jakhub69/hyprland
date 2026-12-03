#!/usr/bin/env bash
# ============================================================
#  Nagrywanie ekranu (wf-recorder) — wersja 2.0
#
#  Użycie:
#    record.sh                 start/stop (przełącznik)
#    record.sh start           menu: monitor/region + audio
#    record.sh stop            zatrzymaj
#    record.sh pause|resume    wstrzymaj/wznów proces
#    record.sh toggle-pause    przełącz pauzę
#    record.sh status          JSON dla Waybara (wskaźnik REC)
#
#  Audio: dźwięk systemowy (monitor sinka), mikrofon albo brak.
#  Pliki: ~/Videos/Screencasts.
# ============================================================
set -uo pipefail

dir="$HOME/Videos/Screencasts"
mkdir -p "$dir"

runtime="${XDG_RUNTIME_DIR:-/tmp}/hypr-record"
mkdir -p "$runtime"
pidfile="$runtime/pid"
filefile="$runtime/file"
startfile="$runtime/start"
modefile="$runtime/mode"
pausedfile="$runtime/paused"
logfile="$runtime/log"

notify() { notify-send -a "Nagrywanie" "$1" "${2:-}" >/dev/null 2>&1 || true; }

is_running() {
    [[ -f "$pidfile" ]] || return 1
    local pid
    pid="$(cat "$pidfile" 2>/dev/null || true)"
    [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null
}

cleanup_state() {
    rm -f "$pidfile" "$filefile" "$startfile" "$modefile" "$pausedfile"
}

stop_recording() {
    local pid file
    pid="$(cat "$pidfile" 2>/dev/null || true)"
    file="$(cat "$filefile" 2>/dev/null || true)"

    if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
        # Proces mógł być wstrzymany przez SIGSTOP.
        kill -CONT "$pid" 2>/dev/null || true
        kill -INT "$pid" 2>/dev/null || true

        for _ in {1..40}; do
            kill -0 "$pid" 2>/dev/null || break
            sleep 0.1
        done
        kill -TERM "$pid" 2>/dev/null || true
    fi

    cleanup_state

    if [[ -n "$file" && -f "$file" ]]; then
        notify "Nagranie zapisane" "$file"
    fi
}

audio_args_for() {
    local kind="$1"
    local sink source candidate

    case "$kind" in
        system)
            sink="$(pactl get-default-sink 2>/dev/null || true)"
            [[ -n "$sink" ]] || return 0
            candidate="${sink}.monitor"
            if pactl list short sources 2>/dev/null | awk '{print $2}' | grep -qx "$candidate"; then
                printf '%s\n' "--audio=$candidate"
            fi
            ;;
        mic)
            source="$(pactl get-default-source 2>/dev/null || true)"
            [[ -n "$source" ]] || return 0
            if pactl list short sources 2>/dev/null | awk '{print $2}' | grep -qx "$source"; then
                printf '%s\n' "--audio=$source"
            fi
            ;;
    esac
}

start_recording() {
    command -v wf-recorder >/dev/null 2>&1 || {
        notify "Brak wf-recorder" "Zainstaluj wf-recorder, aby nagrywać ekran."
        return 1
    }

    if is_running; then
        notify "Nagrywanie już trwa" "Kliknij ponownie, aby zatrzymać."
        return 0
    fi

    local choice mode audio geometry mon label file pid
    choice="$(printf '%s\n' \
        "Monitor + dźwięk systemowy" \
        "Monitor + mikrofon" \
        "Monitor bez dźwięku" \
        "Region + dźwięk systemowy" \
        "Region + mikrofon" \
        "Region bez dźwięku" \
        | wofi --dmenu --prompt "nagrywanie" --width 420 --height 300 \
            --cache-file /dev/null --insensitive)" || return 0

    [[ -n "${choice:-}" ]] || return 0

    case "$choice" in
        "Monitor + dźwięk systemowy") mode="monitor"; audio="system" ;;
        "Monitor + mikrofon")        mode="monitor"; audio="mic" ;;
        "Monitor bez dźwięku")      mode="monitor"; audio="none" ;;
        "Region + dźwięk systemowy") mode="region";  audio="system" ;;
        "Region + mikrofon")        mode="region";  audio="mic" ;;
        "Region bez dźwięku")       mode="region";  audio="none" ;;
        *) return 0 ;;
    esac

    local out_args=() audio_args=() audio_label="bez dźwięku"
    if [[ "$mode" == "region" ]]; then
        command -v slurp >/dev/null 2>&1 || {
            notify "Brak slurp" "Zainstaluj slurp, aby wybrać region."
            return 1
        }
        geometry="$(slurp 2>/dev/null)" || return 0
        [[ -n "${geometry:-}" ]] || return 0
        out_args=(-g "$geometry")
        label="region $geometry"
    else
        mon="$(hyprctl monitors -j 2>/dev/null \
            | jq -r '.[] | select(.focused == true) | .name' | head -1 || true)"
        [[ -n "$mon" ]] || mon="$(hyprctl monitors -j 2>/dev/null | jq -r '.[0].name' | head -1 || true)"
        [[ -n "$mon" ]] && out_args=(-o "$mon")
        label="monitor ${mon:-domyślny}"
    fi

    if [[ "$audio" != "none" ]]; then
        mapfile -t audio_args < <(audio_args_for "$audio")
        if (( ${#audio_args[@]} > 0 )); then
            [[ "$audio" == "system" ]] && audio_label="dźwięk systemowy"
            [[ "$audio" == "mic" ]]    && audio_label="mikrofon"
        else
            notify "Brak urządzenia audio" "Nagrywam bez dźwięku."
        fi
    fi

    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"
    : >"$logfile"

    wf-recorder "${out_args[@]}" "${audio_args[@]}" -r "${REC_FPS:-60}" \
        -f "$file" >>"$logfile" 2>&1 &
    pid=$!
    sleep 1

    # Jeśli audio nie wystartowało, spróbuj bez dźwięku.
    if ! kill -0 "$pid" 2>/dev/null && (( ${#audio_args[@]} > 0 )); then
        audio_args=()
        audio_label="bez dźwięku"
        wf-recorder "${out_args[@]}" -r "${REC_FPS:-60}" \
            -f "$file" >>"$logfile" 2>&1 &
        pid=$!
        sleep 1
    fi

    if ! kill -0 "$pid" 2>/dev/null; then
        notify "Nie udało się rozpocząć nagrywania" "szczegóły: $logfile"
        rm -f "$file"
        return 1
    fi

    printf '%s\n' "$pid" >"$pidfile"
    printf '%s\n' "$file" >"$filefile"
    printf '%s\n' "$(date +%s)" >"$startfile"
    printf '%s\n' "$label · $audio_label" >"$modefile"
    rm -f "$pausedfile"

    notify "Nagrywanie rozpoczęte" "$label
Audio: $audio_label
$file"
}

pause_recording() {
    is_running || return 0
    [[ -f "$pausedfile" ]] && return 0
    kill -STOP "$(cat "$pidfile")" 2>/dev/null || return 1
    : >"$pausedfile"
    notify "Nagrywanie wstrzymane" "Wznów przez record.sh resume."
}

resume_recording() {
    is_running || return 0
    [[ -f "$pausedfile" ]] || return 0
    kill -CONT "$(cat "$pidfile")" 2>/dev/null || return 1
    rm -f "$pausedfile"
    notify "Nagrywanie wznowione" "$(cat "$filefile" 2>/dev/null || true)"
}

status_json() {
    is_running || exit 0

    local start now elapsed text file mode
    start="$(cat "$startfile" 2>/dev/null || date +%s)"
    now="$(date +%s)"
    elapsed=$(( now - start ))
    printf -v text '%02d:%02d:%02d' $((elapsed / 3600)) $(((elapsed % 3600) / 60)) $((elapsed % 60))

    file="$(cat "$filefile" 2>/dev/null || true)"
    mode="$(cat "$modefile" 2>/dev/null || true)"

    local label="REC $text"
    local class="recording"
    if [[ -f "$pausedfile" ]]; then
        label="REC ⏸ $text"
        class="paused"
    fi

    jq -cn \
        --arg text "$label" \
        --arg tooltip "$mode
$file
Klik: stop · PPM: pauza" \
        --arg class "$class" \
        '{text:$text, tooltip:$tooltip, class:$class}'
}

case "${1:-toggle}" in
    start)        start_recording ;;
    stop)         stop_recording ;;
    toggle)       if is_running; then stop_recording; else start_recording; fi ;;
    pause)        pause_recording ;;
    resume)       resume_recording ;;
    toggle-pause) if [[ -f "$pausedfile" ]]; then resume_recording; else pause_recording; fi ;;
    status)       status_json ;;
    *)
        echo "użycie: $0 {start|stop|toggle|pause|resume|toggle-pause|status}" >&2
        exit 1
        ;;
esac
