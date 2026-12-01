#!/usr/bin/env bash
# ============================================================
#  hyprscreenshot — build i instalacja do ~/.local
#
#  To nie jest plugin Hyprlanda, tylko samodzielna aplikacja
#  (hyprtoolkit). Fedorowy/COPR hyprtoolkit 0.7.0 nie ma jeszcze
#  Screencopy.hpp, więc skrypt buduje też hyprtoolkit master.
#  Systemowy hyprtoolkit zostaje nietknięty.
#
#  Instaluje:
#    ~/.local/bin/hyprscreenshot
#    ~/.local/share/applications/hyprscreenshot.desktop
#    ~/.local/lib64/libhyprtoolkit.so.7 (nowszy, lokalny)
#
#  Uruchom jako zwykły użytkownik:
#      ./scripts/install-hyprscreenshot.sh
# ============================================================
set -euo pipefail

HT_COMMIT="a543b335fa6fdaf660088af08848ab7bcca3382e"
HS_COMMIT="8491dbe01c77b8dad9cd705df9a74f019aa9454d"
PREFIX="$HOME/.local"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/hyprscreenshot"

# Lokalny hyprtoolkit ma pierwszeństwo przed systemowym.
export PKG_CONFIG_PATH="$PREFIX/lib64/pkgconfig:$PREFIX/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export CMAKE_PREFIX_PATH="$PREFIX${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Uruchom jako zwykły użytkownik, nie root."

missing=()
for p in hyprtoolkit hyprutils pixman-1 libdrm cairo xkbcommon libpng; do
    pkg-config --exists "$p" 2>/dev/null || missing+=("$p")
done
command -v cmake     >/dev/null 2>&1 || missing+=("cmake")
command -v c++       >/dev/null 2>&1 || missing+=("c++")
command -v hyprwayland-scanner >/dev/null 2>&1 || missing+=("hyprwayland-scanner")

if (( ${#missing[@]} > 0 )); then
    warn "Brakuje: ${missing[*]}"
    if command -v dnf >/dev/null 2>&1; then
        info "Instaluję zależności (Fedora)"
        sudo dnf install -y \
            cmake gcc-c++ pkgconf-pkg-config \
            hyprtoolkit-devel hyprutils-devel \
            hyprgraphics-devel aquamarine-devel hyprlang-devel \
            pixman-devel libdrm-devel cairo-devel libxkbcommon-devel libpng-devel \
            hyprwayland-scanner-devel
    elif command -v pacman >/dev/null 2>&1; then
        info "Instaluję zależności (Arch)"
        sudo pacman -S --needed --noconfirm \
            cmake gcc pkgconf hyprwayland-scanner \
            hyprtoolkit hyprutils hyprgraphics aquamarine hyprlang \
            pixman libdrm cairo libxkbcommon libpng pango iniparser abseil-cpp mesa libglvnd
    else
        die "Zainstaluj ręcznie: cmake, g++, pkg-config, hyprtoolkit-devel, hyprutils-devel, hyprgraphics-devel, aquamarine-devel, hyprlang-devel, pixman-devel, libdrm-devel, cairo-devel, libxkbcommon-devel, libpng-devel, hyprwayland-scanner-devel."
    fi
fi

command -v cmake >/dev/null 2>&1 || die "Brak cmake."
command -v hyprwayland-scanner >/dev/null 2>&1 || die "Brak hyprwayland-scanner."

build_hyprtoolkit() {
    local src="$CACHE/hyprtoolkit-src-$HT_COMMIT"
    local build="$CACHE/hyprtoolkit-build-$HT_COMMIT"

    if [[ ! -f "$src/CMakeLists.txt" ]]; then
        info "Pobieram hyprtoolkit ($HT_COMMIT)"
        rm -rf "$src"
        mkdir -p "$src"
        curl -fsSL "https://github.com/hyprwm/hyprtoolkit/archive/$HT_COMMIT.tar.gz" \
            | tar -xz -C "$src" --strip-components=1
    fi

    info "Buduję hyprtoolkit master (Release)"
    rm -rf "$build"
    cmake -S "$src" -B "$build" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DCMAKE_INSTALL_RPATH="$PREFIX/lib64"
    cmake --build "$build" -j"$(nproc)"
    cmake --install "$build"
}

HT_INCLUDE="$(pkg-config --variable=includedir hyprtoolkit 2>/dev/null || true)"
if [[ -z "$HT_INCLUDE" || ! -f "$HT_INCLUDE/hyprtoolkit/core/Screencopy.hpp" ]]; then
    build_hyprtoolkit
    HT_INCLUDE="$(pkg-config --variable=includedir hyprtoolkit)"
fi

[[ -f "$HT_INCLUDE/hyprtoolkit/core/Screencopy.hpp" ]] || \
    die "hyprtoolkit nadal nie ma Screencopy.hpp (zły PKG_CONFIG_PATH?)"

HS_SRC="$CACHE/hyprscreenshot-src-$HS_COMMIT"
HS_BUILD="$CACHE/hyprscreenshot-build-$HS_COMMIT"

if [[ ! -f "$HS_SRC/CMakeLists.txt" ]]; then
    info "Pobieram hyprscreenshot ($HS_COMMIT)"
    rm -rf "$HS_SRC"
    mkdir -p "$HS_SRC"
    curl -fsSL "https://github.com/hyprwm/hyprscreenshot/archive/$HS_COMMIT.tar.gz" \
        | tar -xz -C "$HS_SRC" --strip-components=1
fi

info "Buduję hyprscreenshot (Release)"
rm -rf "$HS_BUILD"
cmake -S "$HS_SRC" -B "$HS_BUILD" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_INSTALL_RPATH="$PREFIX/lib64"
cmake --build "$HS_BUILD" -j"$(nproc)"

info "Instaluję do ~/.local"
cmake --install "$HS_BUILD"

info "Gotowe: $PREFIX/bin/hyprscreenshot"
"$PREFIX/bin/hyprscreenshot" --help | head -20