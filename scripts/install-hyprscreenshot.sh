#!/usr/bin/env bash
# ============================================================
#  hyprscreenshot — build i instalacja do ~/.local
#
#  To nie jest plugin Hyprlanda, tylko samodzielna aplikacja
#  (hyprtoolkit). Fedorowy/COPR hyprtoolkit 0.7.0 nie ma jeszcze
#  Screencopy.hpp, więc skrypt buduje też hyprtoolkit master.
#  Systemowy hyprtoolkit zostaje nietknięty.
#
#  Skrypt pobiera ZAWSZE najnowszy commit main z obu repozytoriów
#  (bez pinowania). Cache jest kluczowany hashem commita.
#
#  Instaluje:
#    ~/.local/bin/hyprscreenshot
#    ~/.local/share/applications/hyprscreenshot.desktop
#    ~/.local/lib64/libhyprtoolkit.so.7 (nowszy, lokalny)
#
#  OCR (--ocr) jest opcjonalny: wymaga tesseract + danych językowych
#  w czasie działania (libtesseract jest ładowany przez dlopen; bez
#  biblioteki używana jest binarka tesseract). Skrypt tylko ostrzega,
#  gdy tesseract nie jest zainstalowany.
#
#  Uruchom jako zwykły użytkownik:
#      ./scripts/install-hyprscreenshot.sh
# ============================================================
set -euo pipefail

HS_REPO="https://github.com/hyprwm/hyprscreenshot.git"
HT_REPO="https://github.com/hyprwm/hyprtoolkit.git"
PREFIX="$HOME/.local"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/hyprscreenshot"

# Arch domyślnie instaluje biblioteki do lib/, Fedora do lib64/.
# Wymuszamy lib64 w obu przypadkach, żeby RPATH binarki był zawsze
# poprawny (inaczej na Archu linker bierze systemowy hyprtoolkit
# i hyprscreenshot segfaultuje).
LIBDIR="lib64"

# Lokalny hyprtoolkit ma pierwszeństwo przed systemowym.
export PKG_CONFIG_PATH="$PREFIX/$LIBDIR/pkgconfig:$PREFIX/lib/pkgconfig:$PREFIX/lib64/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export CMAKE_PREFIX_PATH="$PREFIX${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Uruchom jako zwykły użytkownik, nie root."

missing=()
for p in hyprtoolkit hyprutils pixman-1 libdrm cairo xkbcommon libpng; do
    pkg-config --exists "$p" 2>/dev/null || missing+=("$p")
done
command -v git   >/dev/null 2>&1 || missing+=("git")
command -v cmake >/dev/null 2>&1 || missing+=("cmake")
command -v c++   >/dev/null 2>&1 || missing+=("c++")
command -v hyprwayland-scanner >/dev/null 2>&1 || missing+=("hyprwayland-scanner")

if (( ${#missing[@]} > 0 )); then
    warn "Brakuje: ${missing[*]}"
    if command -v dnf >/dev/null 2>&1; then
        info "Instaluję zależności (Fedora)"
        sudo dnf install -y \
            cmake gcc-c++ git pkgconf-pkg-config \
            hyprtoolkit-devel hyprutils-devel \
            hyprgraphics-devel aquamarine-devel hyprlang-devel \
            pixman-devel libdrm-devel cairo-devel libxkbcommon-devel libpng-devel \
            hyprwayland-scanner-devel
    elif command -v pacman >/dev/null 2>&1; then
        info "Instaluję zależności (Arch)"
        sudo pacman -S --needed --noconfirm \
            cmake gcc git pkgconf hyprwayland-scanner \
            hyprtoolkit hyprutils hyprgraphics aquamarine hyprlang \
            pixman libdrm cairo libxkbcommon libpng pango iniparser abseil-cpp mesa libglvnd
    else
        die "Zainstaluj ręcznie: cmake, g++, git, pkg-config, hyprtoolkit-devel, hyprutils-devel, hyprgraphics-devel, aquamarine-devel, hyprlang-devel, pixman-devel, libdrm-devel, cairo-devel, libxkbcommon-devel, libpng-devel, hyprwayland-scanner-devel."
    fi
fi

command -v cmake >/dev/null 2>&1 || die "Brak cmake."
command -v git >/dev/null 2>&1 || die "Brak git."
command -v hyprwayland-scanner >/dev/null 2>&1 || die "Brak hyprwayland-scanner."

resolve_commit() {
    local repo="$1"
    local commit
    commit="$(git ls-remote "$repo" HEAD | awk 'NR==1 {print $1}')"
    [[ -n "$commit" ]] || die "Nie mogę pobrać najnowszego commita z $repo"
    printf '%s' "$commit"
}

HT_COMMIT="$(resolve_commit "$HT_REPO")"
HS_COMMIT="$(resolve_commit "$HS_REPO")"
info "hyprtoolkit:      $HT_COMMIT"
info "hyprscreenshot:   $HS_COMMIT"

fetch() {
    local repo="$1"
    local commit="$2"
    local dest="$3"

    if [[ ! -f "$dest/CMakeLists.txt" ]]; then
        local slug="${repo#https://github.com/}"
        slug="${slug%.git}"
        info "Pobieram $(basename "$slug") ($commit)"
        rm -rf "$dest"
        mkdir -p "$dest"
        curl -fsSL "https://github.com/${slug}/archive/${commit}.tar.gz" \
            | tar -xz -C "$dest" --strip-components=1
    fi
}

build_hyprtoolkit() {
    local src="$CACHE/hyprtoolkit-src-$HT_COMMIT"
    local build="$CACHE/hyprtoolkit-build-$HT_COMMIT"

    fetch "$HT_REPO" "$HT_COMMIT" "$src"
    info "Buduję hyprtoolkit master (Release)"
    rm -rf "$build"
    cmake -S "$src" -B "$build" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DCMAKE_INSTALL_LIBDIR="$LIBDIR" \
        -DCMAKE_INSTALL_RPATH="$PREFIX/$LIBDIR;$PREFIX/lib"
    cmake --build "$build" -j"$(nproc)"
    cmake --install "$build"
}

HS_SRC="$CACHE/hyprscreenshot-src-$HS_COMMIT"
HS_BUILD="$CACHE/hyprscreenshot-build-$HS_COMMIT"

build_hyprtoolkit

HT_INCLUDE="$(pkg-config --variable=includedir hyprtoolkit)"
[[ -f "$HT_INCLUDE/hyprtoolkit/core/Screencopy.hpp" ]] || \
    die "hyprtoolkit nadal nie ma Screencopy.hpp (zły PKG_CONFIG_PATH?)"

fetch "$HS_REPO" "$HS_COMMIT" "$HS_SRC"
info "Buduję hyprscreenshot (Release)"
rm -rf "$HS_BUILD"
cmake -S "$HS_SRC" -B "$HS_BUILD" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_INSTALL_LIBDIR="$LIBDIR" \
    -DCMAKE_INSTALL_RPATH="$PREFIX/$LIBDIR;$PREFIX/lib"
cmake --build "$HS_BUILD" -j"$(nproc)"

info "Instaluję do ~/.local"
cmake --install "$HS_BUILD"

if command -v tesseract >/dev/null 2>&1; then
    info "OCR: tesseract $(tesseract --version 2>/dev/null | head -1) — --ocr dostępne"
else
    warn "Brak tesseract — hyprscreenshot zadziała, ale bez --ocr."
    warn "Arch: pacman -S tesseract tesseract-data-pol tesseract-data-eng"
    warn "Fedora: dnf install tesseract tesseract-langpack-pol tesseract-langpack-eng"
fi

info "Gotowe: $PREFIX/bin/hyprscreenshot"
"$PREFIX/bin/hyprscreenshot" --help | head -20
