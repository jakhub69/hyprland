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
DOCK_VERSION="0.4.11"
# Fedora/COPR ma tylko 0.3.2, która nie obsługuje IPC Hyprlanda 0.57 (Lua).
# Bierzemy gotową binarkę 0.4.11 z archiwum Arch Linuksa (x86_64, ABI OK)
# i instalujemy ją user-local — bez sudo i bez budowania.
DOCK_PKG_URL="https://archive.archlinux.org/packages/n/nwg-dock-hyprland/nwg-dock-hyprland-${DOCK_VERSION}-1-x86_64.pkg.tar.zst"

install_dock() {
    local tmp="$HOME/.cache/hyprland-setup/nwg-dock-$DOCK_VERSION"

    [[ "$(uname -m)" == "x86_64" ]] || { warn "dock: binarka tylko dla x86_64"; return 1; }
    command -v zstd >/dev/null 2>&1 || { warn "dock: brak zstd"; return 1; }

    info "     instaluję nwg-dock-hyprland $DOCK_VERSION (gotowa binarka)..."
    rm -rf "$tmp"
    mkdir -p "$tmp"
    curl -fsSL "$DOCK_PKG_URL" -o "$tmp/dock.pkg.tar.zst"
    tar --zstd -xf "$tmp/dock.pkg.tar.zst" -C "$tmp"

    install -Dm755 "$tmp/usr/bin/nwg-dock-hyprland" "$HOME/.local/bin/nwg-dock-hyprland"
    rm -rf "$HOME/.local/share/nwg-dock-hyprland"
    install -d "$HOME/.local/share/nwg-dock-hyprland"
    cp -a "$tmp/usr/share/nwg-dock-hyprland/images" "$HOME/.local/share/nwg-dock-hyprland/"
    # nasze ikony wskaźników (akcent #c14a42 zamiast domyślnego cyjanu)
    cp -a "$SRC/config/nwg-dock-hyprland/images/." "$HOME/.local/share/nwg-dock-hyprland/images/"
    cp -a "$SRC/config/nwg-dock-hyprland/style.css" "$HOME/.local/share/nwg-dock-hyprland/style.css"
}

# ------------------------------------------------------------
info "1/6  Włączam repozytoria COPR"
# ------------------------------------------------------------
sudo dnf install -y dnf-plugins-core >/dev/null
sudo dnf copr enable -y lionheartp/Hyprland
sudo dnf copr enable -y erikreider/swayosd
sudo dnf copr enable -y thesapd/headsetcontrol \
    || warn "COPR thesapd/headsetcontrol niedostępny — moduł baterii headsetu pominięty"

# ------------------------------------------------------------
info "2/6  Instaluję Hyprland i dodatki"
# ------------------------------------------------------------
sudo dnf install -y \
    hyprland hyprpaper hyprlock hypridle \
    hyprshutdown hyprpolkitagent hyprpicker hyprsunset hyprland-guiutils \
    xdg-desktop-portal-hyprland \
    waybar kitty fish playerctl fastfetch \
    nemo nemo-fileroller imv loupe mpv gnome-text-editor \
    gvfs gvfs-mtp gvfs-smb udisks2 ntfs-3g \
    grim slurp wl-clipboard cliphist wofi jq dunst ddcutil swappy curl unzip xdg-user-dirs \
    tesseract tesseract-langpack-pol tesseract-langpack-eng wtype \
    pavucontrol wf-recorder swayosd libnotify \
    xdg-desktop-portal xdg-desktop-portal-gtk \
    nm-connection-editor zstd

# Dock instalujemy user-local; błąd nie blokuje reszty instalacji
if ! install_dock; then
    warn "Nie udało się zainstalować nwg-dock-hyprland — dock pominięty"
fi

# headsetcontrol: bateria bezprzewodowego headsetu w Waybar
sudo dnf install -y headsetcontrol \
    || warn "Nie udało się zainstalować headsetcontrol — moduł baterii headsetu pominięty"

# Polskie tłumaczenia Nemo/Cinnamon (opcjonalne)
sudo dnf install -y cinnamon-translations \
    || warn "Brak tłumaczeń Cinnamon/Nemo — interfejs Nemo może zostać po angielsku"

# ------------------------------------------------------------
info "3/6  Instaluję czcionkę JetBrainsMono Nerd Font"
# ------------------------------------------------------------
"$SRC/scripts/install-fonts.sh"

# ------------------------------------------------------------
info "4/6  Backup obecnych konfiguracji -> $BACKUP"
# ------------------------------------------------------------
mkdir -p "$BACKUP"
for d in hypr waybar kitty fish dunst wofi fastfetch swayosd swappy nwg-dock-hyprland gtk-3.0 gtk-4.0; do
    if [[ -e "$HOME/.config/$d" ]]; then
        cp -a "$HOME/.config/$d" "$BACKUP/"
        info "     zapisano ~/.config/$d"
    fi
done

# ------------------------------------------------------------
info "5/6  Kopiuję konfiguracje"
# ------------------------------------------------------------
mkdir -p "$HOME/.config"
for d in hypr waybar kitty fish dunst wofi fastfetch swayosd swappy nwg-dock-hyprland gtk-3.0 gtk-4.0; do
    rm -rf "$HOME/.config/$d"
    cp -a "$SRC/config/$d" "$HOME/.config/"
done

chmod +x "$HOME/.config/hypr/scripts/"*.sh
chmod +x "$HOME/.config/waybar/scripts/"*.sh
chmod +x "$HOME/.config/fish/greeting.py"

# Domyślne aplikacje: Loupe (obrazy), mpv (wideo), Nemo (foldery),
# File Roller (archiwa), Text Editor (tekst).
"$SRC/scripts/set-defaults.sh" || warn "Nie udało się ustawić domyślnych aplikacji."

# Skróty Nemo (Obrazy, Pobrane, Wideo, Dokumenty, Muzyka).
"$SRC/scripts/set-bookmarks.sh" || warn "Nie udało się ustawić bookmarks Nemo."

# Domyślne przypięte aplikacje w docku — tylko gdy nie ma własnej listy
if [[ ! -f "$HOME/.cache/nwg-dock-pinned" ]]; then
    install -Dm644 "$SRC/config/nwg-dock-hyprland/pinned" "$HOME/.cache/nwg-dock-pinned"
    info "     dock: domyślnie przypięte kitty, Firefox, Nemo"
fi

# fumon (uwsm): opóźnij sprawdzanie failed units, żeby nie zgłaszał
# przejściowych błędów portali z poprzedniej sesji
if [[ -f "$HOME/.config/systemd/user/fumon.service.d/10-delay.conf" ]]; then
    mkdir -p "$BACKUP"
    cp -a "$HOME/.config/systemd/user/fumon.service.d/10-delay.conf" \
        "$BACKUP/fumon-10-delay.conf"
fi
install -Dm644 "$SRC/config/systemd/user/fumon.service.d/10-delay.conf" \
    "$HOME/.config/systemd/user/fumon.service.d/10-delay.conf"
systemctl --user daemon-reload 2>/dev/null || true
systemctl --user try-restart fumon.service 2>/dev/null || true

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

# Firefox: profil może być w ~/.mozilla/firefox (starsze wersje),
# w $XDG_CONFIG_HOME/mozilla/firefox (obecne) albo w Flatpaku.
for root in "$HOME/.mozilla/firefox" \
            "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox" \
            "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox"; do
    for p in "$root"/*/; do
        [[ -f "$p/prefs.js" || -f "$p/times.json" ]] || continue
        touch "$p/user.js"
        grep -q 'middlemouse.paste' "$p/user.js" 2>/dev/null || \
            echo 'user_pref("middlemouse.paste", false);' >> "$p/user.js"
    done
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
