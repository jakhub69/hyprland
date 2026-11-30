#!/usr/bin/env bash
# Wywoływane przez: wl-paste --primary --watch
# Czyści PRIMARY selection, żeby middle-click nie miał czego wkleić.
set -uo pipefail

data="$(cat)"
[[ -z "$data" ]] && exit 0

wl-copy --primary --clear 2>/dev/null || true
