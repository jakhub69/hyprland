#!/usr/bin/env bash
# Launcher aplikacji: wofi w trybie drun — pełna lista od razu.
set -euo pipefail

exec wofi --show drun --prompt "aplikacje" --width 720 --height 520 --cache-file /dev/null
