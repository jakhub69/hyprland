#!/usr/bin/env bash
read -r up _ < /proc/uptime
up=${up%.*}

if (( up < 3600 )); then
    printf '%dm\n' $((up / 60))
elif (( up < 86400 )); then
    printf '%dh %dm\n' $((up / 3600)) $(((up % 3600) / 60))
else
    printf '%dd %dh\n' $((up / 86400)) $(((up % 86400) / 3600))
fi
