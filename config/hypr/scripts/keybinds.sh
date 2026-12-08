#!/usr/bin/env bash
# Ściągawka wszystkich skrótów — wyświetlana w mniejszym (less).
set -euo pipefail

k() { printf '  \033[36m%-26s\033[0m %s\n' "$1" "$2"; }
h() { printf '\n\033[1;33m%s\033[0m\n' "$1"; }

page() {
    if command -v less >/dev/null 2>&1; then
        less -R
    elif command -v more >/dev/null 2>&1; then
        # more nie obsługuje ANSI — zdejmujemy kolory, żeby nie było śmieci.
        sed -E 's/\x1B\[[0-9;]*[mK]//g' | more
    else
        cat
    fi
}

{
    printf '\033[1mSkróty klawiszowe · Hyprland\033[0m  \033[2m(q — zamknij, / — szukaj)\033[0m\n'

    h "APLIKACJE I NARZĘDZIA"
    k "SUPER + Return"          "terminal (kitty)"
    k "SUPER + R"               "command palette (aplikacje, = ? / > : @ # !)"
    k "SUPER + D"               "dock — pokaż/ukryj"
    k "SUPER + E"               "pliki (Nemo)"
    k "SUPER + B"               "przeglądarka (firefox)"
    k "SUPER + K"               "ta ściągawka"
    k "SUPER + W"               "menu tapet (losowa / wybór z folderu)"
    k "SUPER + SHIFT + V"       "historia schowka (cliphist, podgląd obrazów)"
    k "SUPER + SHIFT + A"       "dźwięk (pavucontrol)"
    k "SUPER + SHIFT + N"       "sieć (nm-connection-editor)"
    k "SUPER + SHIFT + C"       "color picker (hyprpicker)"
    k "SUPER + SHIFT + R"       "nagrywanie: menu / stop (wskaźnik REC)"
    k "SUPER + SHIFT + O"       "OCR zaznaczonego obszaru -> schowek"
    k "SUPER + SHIFT + D"       "kalendarz"
    k "SUPER + SHIFT + M"       "centrum powiadomień"
    k "SUPER + SHIFT + I"       "doctor.sh — diagnostyka"
    k "SUPER + L"               "blokada (hyprlock)"
    k "SUPER + Escape"          "menu zasilania (blokada/wyloguj/restart/wyłącz)"
    k "SUPER + SHIFT + Q"       "wylogowanie z zamykaniem aplikacji (hyprshutdown)"

    h "OKNA"
    k "SUPER + Q"               "zamknij okno"
    k "SUPER + V"               "pływające / kafel"
    k "SUPER + P"               "pseudotile"
    k "SUPER + J"               "togglesplit"
    k "SUPER + F"               "fullscreen"
    k "SUPER + SHIFT + F"       "maximize"
    k "SUPER + C"               "wycentruj okno"
    k "SUPER + SHIFT + P"       "przypnij (pin)"
    k "SUPER + strzałki"        "fokus"
    k "SUPER + SHIFT + strzałki" "przesuń okno"
    k "SUPER + CTRL + strzałki"  "zamień okna"
    k "SUPER + ALT + strzałki"   "zmień rozmiar"
    k "SUPER + LPM / PPM"       "przeciąganie / zmiana rozmiaru"

    h "WORKSPACE I MONITORY"
    k "SUPER + 1…0"             "workspace 1–10"
    k "SUPER + SHIFT + 1…0"     "przenieś okno na workspace"
    k "SUPER + Tab"             "poprzedni workspace"
    k "SUPER + S"               "scratchpad"
    k "SUPER + CTRL + S"        "przenieś okno na scratchpad"
    k "SUPER + scroll"          "poprzedni / następny workspace"
    k "SUPER + , / ."           "fokus na DP-1 / DP-2"
    k "SUPER + SHIFT + , / ."   "przenieś okno na DP-1 / DP-2"

    h "MEDIA I JASNOŚĆ"
    k "XF86Audio↑ / ↓"          "głośność (OSD)"
    k "XF86AudioMute"           "wycisz"
    k "XF86AudioMicMute"        "wycisz mikrofon"
    k "XF86AudioPlay/Next/Prev" "odtwarzacz"
    k "XF86MonBrightness↑ / ↓"  "jasność (DDC/CI)"
    k "SUPER + SHIFT + = / -"   "jasność (DDC/CI)"
    k "SUPER + N"               "filtr nocny (hyprsunset)"

    h "EKRAN I NAGRYWANIE"
    k "SUPER + SHIFT + S"       "zrzut obszaru — hyprscreenshot (adnotacje + OCR tekstu)"
    k "SUPER + SHIFT + W"       "zrzut okna + swappy"
    k "Print"                   "cały ekran (szybko)"
    k "SUPER + Print"           "aktywny monitor (szybko)"
    k "SHIFT + Print"           "obszar (szybko)"
    k "ALT + Print"             "okno (szybko)"
    k "SUPER + SHIFT + R"       "nagrywanie: start/stop"

    printf '\n\033[2mŚciągawka: ~/.config/hypr/scripts/keybinds.sh\033[0m\n'
} | page
