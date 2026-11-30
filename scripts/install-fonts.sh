#!/usr/bin/env bash
# Instaluje JetBrainsMono Nerd Font.
# Najpierw próbuje użyć plików z assets/fonts (lokalnie),
# w przeciwnym razie pobiera oficjalne wydanie Nerd Fonts.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="${1:-$HOME/.local/share/fonts/JetBrainsMonoNerdFont}"
URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"

FONTS=(
    JetBrainsMonoNerdFont-Regular.ttf
    JetBrainsMonoNerdFont-Bold.ttf
    JetBrainsMonoNerdFont-Italic.ttf
    JetBrainsMonoNerdFont-BoldItalic.ttf
    JetBrainsMonoNerdFontMono-Regular.ttf
    JetBrainsMonoNerdFontMono-Bold.ttf
    JetBrainsMonoNerdFontMono-Italic.ttf
    JetBrainsMonoNerdFontMono-BoldItalic.ttf
)

mkdir -p "$DEST"

if [[ -f "$SRC/assets/fonts/${FONTS[0]}" ]]; then
    echo "Kopiuję czcionkę z assets/fonts..."
    cp "$SRC"/assets/fonts/JetBrainsMonoNerdFont*.ttf "$DEST/"
else
    echo "Pobieram JetBrainsMono Nerd Font (ok. 128 MB)..."
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl -fL --retry 3 --progress-bar -o "$tmp/font.zip" "$URL"
    unzip -q "$tmp/font.zip" -d "$tmp/fonts"
    for f in "${FONTS[@]}"; do
        install -m 644 "$tmp/fonts/$f" "$DEST/$f"
    done
fi

fc-cache -f "$DEST" >/dev/null
echo "Czcionka zainstalowana: $DEST"
