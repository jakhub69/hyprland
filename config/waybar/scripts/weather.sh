#!/usr/bin/env bash
# ============================================================
#  Waybar: pogoda z wttr.in (JSON)
#
#  Konfiguracja:
#    ~/.config/hypr/weather-location   jedno miasto, np. "Gliwice"
#    WEATHER_LOCATION                  opcjonalny override (env)
#    WEATHER_TTL                       czas cache w sekundach (domyślnie 900)
#
#  Bez sieci pokazuje ostatni cache, a gdy go nie ma — nic
#  (moduł znika przez hide-empty-text).
#
#  Użycie: weather.sh [full]
# ============================================================
set -uo pipefail

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/hypr"
loc="${WEATHER_LOCATION:-}"
loc_file="${WEATHER_LOCATION_FILE:-$HOME/.config/hypr/weather-location}"

# Jeśli nie ma env, użyj pliku z jednym miastem.
if [[ -z "$loc" && -f "$loc_file" ]]; then
    loc="$(head -n1 "$loc_file" 2>/dev/null | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    [[ "$loc" == \#* ]] && loc=""
fi

# Cache per lokalizacja — zmiana miasta nie zwraca starych danych.
loc_hash="$(printf '%s' "${loc:-auto}" | sha256sum | cut -c1-16)"
cache="$cache_dir/weather-$loc_hash.json"
stamp="$cache_dir/weather-$loc_hash.ts"
ttl="${WEATHER_TTL:-900}"

mkdir -p "$cache_dir"

url="https://wttr.in/${loc}?format=j1"
if [[ "${1:-}" == "full" ]]; then
    command -v curl >/dev/null 2>&1 || exit 1
    if command -v kitty >/dev/null 2>&1; then
        exec kitty --hold -e bash -lc "curl -fsSL --max-time 15 'https://wttr.in/${loc}?0'"
    fi
    exec curl -fsSL --max-time 15 "https://wttr.in/${loc}?0"
fi

data=""
now="$(date +%s)"

if [[ -s "$cache" && -s "$stamp" ]]; then
    ts="$(cat "$stamp" 2>/dev/null || echo 0)"
    if [[ "$ts" =~ ^[0-9]+$ ]] && (( now - ts < ttl )); then
        data="$(cat "$cache" 2>/dev/null || true)"
    fi
fi

if [[ -z "$data" ]] && command -v curl >/dev/null 2>&1; then
    fetched="$(curl -fsSL --max-time 8 "$url" 2>/dev/null || true)"
    if [[ -n "$fetched" ]] && jq -e '.current_condition[0]' >/dev/null 2>&1 <<<"$fetched"; then
        data="$fetched"
        printf '%s' "$data" >"$cache"
        printf '%s\n' "$now" >"$stamp"
    fi
fi

[[ -n "$data" ]] || data="$(cat "$cache" 2>/dev/null || true)"
jq -e '.current_condition[0]' >/dev/null 2>&1 <<<"${data:-}" || exit 0

cur="$(jq -r '.current_condition[0]' <<<"$data")"
temp="$(jq -r '.temp_C // "?"' <<<"$cur")"
feels="$(jq -r '.FeelsLikeC // "?"' <<<"$cur")"
desc="$(jq -r '.weatherDesc[0].value // ""' <<<"$cur")"
humidity="$(jq -r '.humidity // "?"' <<<"$cur")"
wind="$(jq -r '.windspeedKmph // "?"' <<<"$cur")"
winddir="$(jq -r '.winddir16Point // ""' <<<"$cur")"
uv="$(jq -r '.uvIndex // "?"' <<<"$cur")"
code="$(jq -r '.weatherCode // ""' <<<"$cur")"
area="$(jq -r '.nearest_area[0].areaName[0].value // ""' <<<"$data")"

case "$code" in
    113) icon=$'\uf185' ;;                                  # słońce
    116) icon=$'\uf0c2' ;;                                  # częściowe zachmurzenie
    119|122) icon=$'\uf0c2' ;;                              # chmury
    143|248|260) icon=$'\uf0c9' ;;                          # mgła
    200|386|389|392|395) icon=$'\uf0e7' ;;                  # burza
    179|182|185|227|230|320|323|326|329|332|335|338|350|368|371|374|377)
        icon=$'\uf2dc' ;;                                  # śnieg
    *) icon=$'\uf043' ;;                                    # deszcz / inne
esac

forecast="$(jq -r '
    .weather[1:4][]
    | "\(.date): \(.mintempC)…\(.maxtempC)°C"
' <<<"$data" 2>/dev/null | tr '\n' '\r')"

tooltip="$(printf '%s\r%s, %s°C (odczuwalna %s°C)\rWilgotność: %s%% · wiatr: %s %s km/h · UV: %s\r%s' \
    "${area:-Pogoda}" "$desc" "$temp" "$feels" "$humidity" "$winddir" "$wind" "$uv" "${forecast%$'\r'}")"

jq -cn \
    --arg text "$icon ${temp}°C" \
    --arg tooltip "$tooltip" \
    --arg class "weather" \
    '{text:$text, tooltip:$tooltip, class:$class}'
