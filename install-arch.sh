#!/usr/bin/env bash
# ============================================================
#  Hyprland 0.57+ — instalator dla Arch Linux
#  Ten sam setup co install.sh (Fedora), ale pacman + AUR.
#
#  Uruchom jako zwykły użytkownik:
#      ./install-arch.sh
# ============================================================
set -euo pipefail

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Uruchom jako zwykły użytkownik, nie root."
[[ -f /etc/os-release ]] || die "Brak /etc/os-release."
# shellcheck disable=SC1091
. /etc/os-release
[[ "${ID:-}" == "arch" || "${ID_LIKE:-}" == *arch* ]] || die "To nie Arch Linux."
command -v pacman >/dev/null || die "Brak pacman."

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config/backup-hyprland-arch-$(date +%Y%m%d-%H%M%S)"

# yay musi być przed pakietami z AUR (i przed dotfiles).
install_yay() {
    if command -v yay >/dev/null 2>&1; then
        info "     yay już jest — pomijam"
        return 0
    fi

    info "     yay nie znaleziony — instaluję z AUR"
    sudo pacman -S --needed --noconfirm base-devel git go \
        || { warn "Nie udało się doinstalować base-devel/git/go"; return 1; }

    local tmp
    tmp="$(mktemp -d)"
    if ! git clone --depth=1 https://aur.archlinux.org/yay.git "$tmp/yay"; then
        warn "Nie udało się sklonować yay z AUR"
        rm -rf "$tmp"
        return 1
    fi

    if ! (cd "$tmp/yay" && makepkg -si --noconfirm); then
        warn "Budowa/instalacja yay nie udała się"
        rm -rf "$tmp"
        return 1
    fi

    rm -rf "$tmp"
    command -v yay >/dev/null 2>&1
}

# ------------------------------------------------------------
info "1/6  Instaluję yay i pakiety (oficjalne + AUR)"
# ------------------------------------------------------------
install_yay || warn "yay niedostępny — pakiety AUR będą wymagały ręcznej instalacji"
packages=(
    hyprland hyprpaper hyprlock hypridle hyprsunset hyprpicker hyprpolkitagent
    xdg-desktop-portal-hyprland xdg-desktop-portal xdg-desktop-portal-gtk
    waybar nwg-dock-hyprland kitty fish playerctl fastfetch firefox headsetcontrol
    nemo nemo-fileroller imv loupe mpv gnome-text-editor
    gvfs gvfs-mtp gvfs-smb udisks2 ntfs-3g
    grim slurp wl-clipboard cliphist wofi jq dunst ddcutil pacman-contrib less
    tesseract tesseract-data-pol tesseract-data-eng wtype
    pavucontrol wf-recorder swappy libnotify
    networkmanager network-manager-applet polkit
    pipewire pipewire-pulse wireplumber libpulse
    python curl unzip noto-fonts fakeroot xdg-user-dirs cinnamon-translations
    hyprshutdown hyprland-guiutils swayosd
)

missing=()
for p in "${packages[@]}"; do
    if sudo pacman -S --needed --noconfirm "$p" >/dev/null 2>&1; then
        :
    else
        missing+=("$p")
    fi
done

if (( ${#missing[@]} > 0 )); then
    helper=""
    command -v yay  >/dev/null 2>&1 && helper="yay"
    [[ -z "$helper" ]] && command -v paru >/dev/null 2>&1 && helper="paru"

    if [[ -n "$helper" ]]; then
        info "     AUR ($helper): ${missing[*]}"
        "$helper" -S --needed --noconfirm "${missing[@]}" \
            || warn "Nie wszystkie pakiety AUR się zainstalowały — sprawdź output."
    else
        warn "Brak yay/paru. Doinstaluj ręcznie: ${missing[*]}"
        warn "Najważniejsze opcjonalne: hyprshutdown, hyprland-guiutils, swayosd."
    fi
fi

# ------------------------------------------------------------
info "2/6  Backup obecnych konfiguracji -> $BACKUP"
# ------------------------------------------------------------
mkdir -p "$BACKUP"
for d in hypr waybar kitty fish dunst wofi fastfetch swayosd swappy nwg-dock-hyprland gtk-3.0 gtk-4.0; do
    if [[ -e "$HOME/.config/$d" ]]; then
        cp -a "$HOME/.config/$d" "$BACKUP/"
        info "     zapisano ~/.config/$d"
    fi
done

# ------------------------------------------------------------
info "3/6  Kopiuję konfiguracje"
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
info "4/6  Instaluję czcionkę JetBrainsMono Nerd Font"
# ------------------------------------------------------------
"$SRC/scripts/install-fonts.sh"

# ------------------------------------------------------------
info "5/6  Wyłączam wklejanie middle-click (GTK + Firefox)"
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
    warn "nvidia_drm.modeset != 1 — dla NVIDIA dodaj nvidia_drm.modeset=1 do parametrów jądra."
fi

if command -v Hyprland >/dev/null 2>&1; then
    Hyprland --version | head -1
    if Hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua" >/tmp/hypr-verify.log 2>&1; then
        info "     konfiguracja Lua — OK"
    else
        warn "Hyprland --verify-config zgłosił problem:"
        tail -5 /tmp/hypr-verify.log
    fi
fi

if command -v waybar >/dev/null 2>&1; then
    waybar --version || true
fi
if fc-list | grep -qi "JetBrainsMono Nerd Font"; then
    info "     czcionka widoczna — OK"
else
    warn "Nie widzę JetBrainsMono Nerd Font w fc-list."
fi

cat <<EOF

============================================================
 GOTOWE (Arch Linux).
============================================================
 1. Wyloguj się.
 2. Wybierz sesję "Hyprland" w swoim display managerze.
 3. Zaloguj się.

 Uwagi:
  - Hyprland musi być w wersji 0.57+ (konfiguracja Lua).
  - NVIDIA: wymagane nvidia_drm.modeset=1.
  - AUR (jeśli nie miałeś yay/paru): hyprshutdown, hyprland-guiutils,
    swayosd — bez nich niektóre skróty/OSD będą niedostępne.
  - Aplikacje (Vesktop/Spotify/Steam) są opcjonalne; autostart-apps.sh
    sam je wykrywa.

 Rollback: $SRC/uninstall.sh (usuwa configi; pakiety zostają)
============================================================
EOF
