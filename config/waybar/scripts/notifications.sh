#!/usr/bin/env bash
n=$(dunstctl count displayed 2>/dev/null || echo 0)

if [[ "$n" =~ ^[0-9]+$ ]] && (( n > 0 )); then
    printf '\uf0f3 %s\n' "$n"
else
    printf '\uf0f3\n'
fi
