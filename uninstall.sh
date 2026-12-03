#!/usr/bin/env bash
# Cofa konfigurację Hyprlanda i przywraca poprzednie pliki z backupu.
set -euo pipefail

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

[[ $EUID -ne 0 ]] || { echo "Uruchom jako zwykły użytkownik." >&2; exit 1; }

LATEST="$(ls -dt "$HOME"/.config/backup-hyprland-* 2>/dev/null | head -1 || true)"

if [[ -n "${LATEST:-}" ]]; then
    info "Przywracam konfiguracje z: $LATEST"
    for d in hypr waybar kitty fish dunst wofi fastfetch swayosd swappy nwg-dock-hyprland gtk-3.0 gtk-4.0; do
        if [[ -e "$LATEST/$d" ]]; then
            rm -rf "$HOME/.config/$d"
            cp -a "$LATEST/$d" "$HOME/.config/"
            info "  przywrócono ~/.config/$d"
        else
            rm -rf "$HOME/.config/$d"
            info "  usunięto ~/.config/$d (brak w backupie)"
        fi
    done
else
    warn "Nie znalazłem backupu — usuwam tylko konfiguracje Hyprlanda."
    for d in hypr waybar kitty fish dunst wofi fastfetch swayosd swappy nwg-dock-hyprland gtk-3.0 gtk-4.0; do
        rm -rf "$HOME/.config/$d"
    done
fi

if command -v dnf >/dev/null 2>&1; then
    read -r -p "Usunąć także pakiety Hyprlanda i repozytorium COPR? [t/N] " ans
    if [[ "${ans:-}" =~ ^[tTyY]$ ]]; then
        info "Usuwam pakiety"
        sudo dnf remove -y \
            hyprland hyprpaper hyprlock hypridle fastfetch \
            hyprlauncher hyprshutdown hyprpolkitagent hyprpicker hyprsunset swayosd \
            nwg-dock-hyprland headsetcontrol xdg-desktop-portal-hyprland || true
        sudo dnf copr remove -y lionheartp/Hyprland || true
        sudo dnf copr remove -y erikreider/swayosd || true
        sudo dnf copr remove -y thesapd/headsetcontrol || true
    fi
else
    info "Brak dnf (np. Arch) — przywrócono tylko konfiguracje; pakiety zostają."
fi

# fumon: przywróć poprzedni drop-in albo usuń nasz
if [[ -n "${LATEST:-}" && -f "$LATEST/fumon-10-delay.conf" ]]; then
    install -Dm644 "$LATEST/fumon-10-delay.conf" \
        "$HOME/.config/systemd/user/fumon.service.d/10-delay.conf"
    info "  przywrócono fumon.service.d/10-delay.conf"
else
    rm -f "$HOME/.config/systemd/user/fumon.service.d/10-delay.conf"
    rmdir "$HOME/.config/systemd/user/fumon.service.d" 2>/dev/null || true
fi
systemctl --user daemon-reload 2>/dev/null || true
systemctl --user try-restart fumon.service 2>/dev/null || true

pkill -f '[n]wg-dock-hyprland' 2>/dev/null || true
rm -f "$HOME/.local/bin/nwg-dock-hyprland"
rm -rf "$HOME/.local/share/nwg-dock-hyprland"
rm -rf "$HOME/.cache/hyprland-setup"
rm -f "$HOME/.cache/nwg-dock-pinned"

info "Gotowe."
