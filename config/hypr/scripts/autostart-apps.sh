#!/usr/bin/env bash
# Autostart Vesktop / Spotify / Steam / OpenMouse — ścieżki zależne od
# dystrybucji. Okna trafiają na workspace 6 / 2 / 3 przez reguły
# w hyprland.lua.
set -uo pipefail

launch() {
    setsid "$@" >/dev/null 2>&1 &
}

# Vesktop: PATH (Arch AUR) albo /opt (oficjalny tarball)
if command -v vesktop >/dev/null 2>&1; then
    launch vesktop
elif [[ -x /opt/Vesktop/vesktop ]]; then
    launch /opt/Vesktop/vesktop
fi

# Spotify: natywny (Arch AUR) albo Flatpak
if command -v spotify >/dev/null 2>&1; then
    launch spotify
elif command -v flatpak >/dev/null 2>&1 && flatpak info com.spotify.Client >/dev/null 2>&1; then
    launch flatpak run com.spotify.Client
fi

# Steam
if command -v steam >/dev/null 2>&1; then
    launch steam
fi

# OpenMouse Desktop: PATH (~/.local/bin) albo lokalny katalog
if command -v openmouse-desktop >/dev/null 2>&1; then
    launch openmouse-desktop
elif [[ -x "$HOME/.local/share/openmouse-desktop/openmouse-desktop" ]]; then
    launch "$HOME/.local/share/openmouse-desktop/openmouse-desktop"
fi
