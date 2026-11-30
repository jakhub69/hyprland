#!/usr/bin/env bash
months=(I II III IV V VI VII VIII IX X XI XII)
m=$((10#$(date +%m) - 1))
printf '%s %s %s %s\n' "$(date +%d)" "${months[$m]}" "$(date +%Y)" "$(date +%H:%M)"
