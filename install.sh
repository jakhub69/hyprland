#!/usr/bin/env bash
# ============================================================
#  Hyprland 0.57 na Fedora 45 — instalator
#  Sprzęt: Ryzen 7 5700X3D · RTX 4070 · DP-1 1440p@280 · DP-2 1440p@165
#
#  Uruchom jako zwykły użytkownik:
#      ./install.sh
#  Skrypt sam poprosi o hasło sudo.
# ============================================================
set -euo pipefail

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Uruchom jako zwykły użytkownik, nie root."
command -v dnf >/dev/null || die "Brak dnf — to nie jest Fedora?"

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config/backup-hyprland-$(date +%Y%m%d-%H%M%S)"

# ------------------------------------------------------------
info "1/6  Włączam repozytorium COPR lionheartp/Hyprland"
# ------------------------------------------------------------
sudo dnf install -y dnf-plugins-core >/dev/null
sudo dnf copr enable -y lionheartp/Hyprland
sudo dnf copr enable -y erikreider/swayosd

# ------------------------------------------------------------
info "2/6  Instaluję Hyprland i dodatki"
# ------------------------------------------------------------
sudo dnf install -y \
    hyprland hyprpaper hyprlock hypridle \
    hyprlauncher hyprshutdown hyprpolkitagent hyprpicker hyprsunset hyprland-guiutils \
    xdg-desktop-portal-hyprland \
    waybar kitty fish playerctl \
    grim slurp wl-clipboard cliphist wofi jq dunst ddcutil swappy curl unzip \
    pavucontrol wf-recorder swayosd libnotify \
    xdg-desktop-portal xdg-desktop-portal-gtk \
    nm-connection-editor

# ------------------------------------------------------------
info "3/6  Instaluję czcionkę JetBrainsMono Nerd Font"
# ------------------------------------------------------------
"$SRC/scripts/install-fonts.sh"

# ------------------------------------------------------------
info "4/6  Backup obecnych konfiguracji -> $BACKUP"
# ------------------------------------------------------------
mkdir -p "$BACKUP"
for d in hypr waybar kitty fish dunst wofi swayosd swappy; do
    if [[ -e "$HOME/.config/$d" ]]; then
        cp -a "$HOME/.config/$d" "$BACKUP/"
        info "     zapisano ~/.config/$d"
    fi
done

# ------------------------------------------------------------
info "5/6  Kopiuję konfiguracje"
# ------------------------------------------------------------
mkdir -p "$HOME/.config"
for d in hypr waybar kitty fish dunst wofi swayosd swappy; do
    rm -rf "$HOME/.config/$d"
    cp -a "$SRC/config/$d" "$HOME/.config/"
done

chmod +x "$HOME/.config/hypr/scripts/"*.sh
chmod +x "$HOME/.config/waybar/scripts/"*.sh
chmod +x "$HOME/.config/fish/greeting.py"

# ------------------------------------------------------------
info "5b/6  Wyłączam wklejanie middle-click (GTK + Firefox)"
# ------------------------------------------------------------
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface gtk-enable-primary-paste false 2>/dev/null || true
fi

for v in 3.0 4.0; do
    f="$HOME/.config/gtk-$v/settings.ini"
    mkdir -p "$(dirname "$f")"
    if [[ -f "$f" ]] && grep -q '^gtk-enable-primary-paste' "$f"; then
        sed -i 's/^gtk-enable-primary-paste.*/gtk-enable-primary-paste=false/' "$f"
    elif [[ -f "$f" ]] && grep -q '^\[Settings\]' "$f"; then
        sed -i '/^\[Settings\]/a gtk-enable-primary-paste=false' "$f"
    else
        printf '[Settings]\ngtk-enable-primary-paste=false\n' >> "$f"
    fi
done

for p in "$HOME"/.mozilla/firefox/*/; do
    [[ -d "$p" ]] || continue
    touch "$p/user.js"
    grep -q 'middlemouse.paste' "$p/user.js" 2>/dev/null || \
        echo 'user_pref("middlemouse.paste", false);' >> "$p/user.js"
done

# ------------------------------------------------------------
info "6/6  Weryfikacja"
# ------------------------------------------------------------
if [[ "$(cat /sys/module/nvidia_drm/parameters/modeset 2>/dev/null)" == "Y" ]]; then
    info "     nvidia_drm.modeset=1 — OK"
else
    warn "nvidia_drm.modeset != 1 — dodaj nvidia_drm.modeset=1 do parametrów jądra!"
fi

Hyprland --version || true
waybar --version  || true
if fc-list | grep -qi "JetBrainsMono Nerd Font"; then
    info "     czcionka widoczna w systemie — OK"
else
    warn "Nie widzę czcionki JetBrainsMono Nerd Font w fc-list"
fi

cat <<EOF

============================================================
 GOTOWE.
============================================================
 1. Wyloguj się.
 2. Na ekranie logowania (Plasma Login Manager) wybierz sesję
    "Hyprland".
 3. Zaloguj się.

 Pierwsze uruchomienie może chwilę potrwać (shadery NVIDIA).

 Przydatne:
   hyprctl reload            — przeładuj konfigurację
   hyprctl configerrors      — sprawdź błędy konfiguracji
   hyprctl monitors          — stan monitorów

 Rollback:
   $SRC/uninstall.sh

 Konfiguracja:
   ~/.config/hypr/hyprland.lua
   ~/.config/waybar/config.jsonc + style.css
   ~/.config/kitty/kitty.conf
   ~/.config/fish/
============================================================
EOF
