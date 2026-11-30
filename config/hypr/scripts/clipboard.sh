#!/usr/bin/env bash
# Wybór wpisu z historii schowka (cliphist) przez wofi.
set -euo pipefail

entry="$(cliphist list | wofi --dmenu --prompt "clipboard" --width 760 --height 420 --cache-file /dev/null)" || exit 0
[[ -z "${entry:-}" ]] && exit 0

printf '%s' "$entry" | cliphist decode | wl-copy
