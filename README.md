# Hyprland 0.57 — dotfiles

Kompletny setup Hyprlanda z konfiguracją w **Lua**: Waybar, wofi, blur i
przezroczystość, tapety z rotacją, OSD, menu zasilania, zrzuty ekranu,
nagrywanie i ściągawka skrótów. Instalatory dla **Fedory** i **Archa**.

![Podgląd](docs/preview.png)

Więcej: [ściągawka skrótów](docs/keybinds.png) · [menu zasilania](docs/power-menu.png) · [powitanie](docs/greeting.png)

## Funkcje

- Hyprland **0.57+** z konfiguracją Lua (`hyprland.lua`)
- Waybar: rzymskie workspace'y, MPRIS, CPU/RAM, powiadomienia, data
- wofi: launcher aplikacji, historia schowka, menu zasilania i tapet
- blur + przezroczystość (nieaktywne okna oraz terminal)
- tapety z folderu, losowa rotacja i menu wyboru
- OSD głośności (SwayOSD), jasność DDC/CI, filtr nocny (hyprsunset)
- blokada i wygaszanie z warunkami: dźwięk, mikrofon, fullscreen
- zrzuty ekranu (grim + swappy) i nagrywanie (wf-recorder)
- skrót `SUPER+K` ze ściągawką, `SUPER+SHIFT+I` z diagnostyką
- instalatory Fedora / Arch, backup configów i rollback

## Wymagania

- Hyprland **0.57+** (konfiguracja Lua; starsze wersje nie wczytają `hyprland.lua`)
- Wayland, PipeWire, polkit, portale XDG
- Opcjonalnie NVIDIA — domyślne zmienne środowiskowe są w `hyprland.lua`;
  dla AMD/Intel usuń sekcję NVIDIA
- Domyślna konfiguracja zakłada dwa monitory (DP-1/DP-2); podmień
  `hl.monitor(...)` i reguły workspace'ów na swój układ

## Instalacja

### Fedora

```bash
git clone https://github.com/jakhub69/hyprland.git ~/hyprland-setup
cd ~/hyprland-setup
./install.sh
```

Instalator używa COPR `lionheartp/Hyprland` i pakietów Fedory.

### Arch Linux

```bash
git clone https://github.com/jakhub69/hyprland.git ~/hyprland-setup
cd ~/hyprland-setup
./install-arch.sh
```

Instalator używa `pacman` + AUR (`yay`/`paru`) m.in. dla `hyprshutdown`,
`hyprland-guiutils` i `swayosd`. Wymaga Hyprland 0.57+.

Oba instalatory:

- robią backup do `~/.config/backup-hyprland-*`,
- kopiują konfiguracje i nadają prawa skryptom,
- instalują czcionkę JetBrainsMono Nerd Font,
- wyłączają wklejanie middle-click w GTK/Firefox,
- sprawdzają konfigurację Hyprlanda.

Po instalacji wyloguj się i wybierz sesję **Hyprland** w swoim display
managerze.

## Struktura

```
config/hypr/       hyprland.lua, hyprpaper, hyprlock, hypridle,
                   hyprsunset, scripts/
config/waybar/     config.jsonc, style.css, scripts/
config/kitty/      kitty.conf
config/fish/       powitanie, prompt, dinosaur.txt
config/wofi/       launcher i menu (style)
config/dunst/      powiadomienia
config/swayosd/    OSD
config/swappy/     edytor zrzutów
install.sh         instalator Fedora
install-arch.sh    instalator Arch Linux
uninstall.sh       rollback configów
scripts/           instalacja czcionek itd.
docs/              zrzuty do README
```

## Konfiguracja

- **Monitory:** `hl.monitor(...)` w `hyprland.lua`.
- **Wygląd:** `general.gaps_*`, `decoration.rounding`,
  `decoration.blur`, `decoration.active_opacity` / `inactive_opacity`.
- **Kolory:** `general.col`, `config/waybar/style.css`, `config/kitty/kitty.conf`.
- **Skróty:** `hl.bind(...)` w `hyprland.lua`.
- **Autostart:** `~/.config/hypr/scripts/autostart-apps.sh` (przykład:
  Vesktop, Spotify, Steam) + reguły `workspace` w `hyprland.lua`.
- **Tapety:** `WALLPAPER_DIR` (domyślnie `~/Obrazy/tapety`), menu pod `SUPER+W`.
- **Filtr nocny:** `config/hypr/hyprsunset.conf`.
- **OSD / audio:** SwayOSD, `pavucontrol`.
- **Zrzuty / nagrywanie:** `config/hypr/scripts/screenshot.sh` i `record.sh`.
- **Diagnostyka:** `config/hypr/scripts/doctor.sh` (`SUPER+SHIFT+I`).

## Domyślny wygląd

| Ustawienie | Wartość |
|---|---|
| Tło | `#1a1917` + tapety |
| Ramka aktywna | `#6c423b` |
| Ramka nieaktywna | `#3b3736` |
| Grubość ramki | 2 px |
| Gaps | `gaps_in = 6`, `gaps_out = 12` |
| Zaokrąglenia | `rounding = 10` |
| Blur | `size = 10`, `passes = 3`, `vibrancy = 0.25` |
| Przezroczystość | nieaktywne `0.8`; kitty `0.65` (reguła `kitty-opacity`) |
| Pasek | 34 px, `#1a1917`, tekst `#dad9d7`, akcent `#c14a42` |
| Terminal | kitty, JetBrainsMono Nerd Font Mono 11.5, padding 10 |
| Prompt | `user@host ➜` (dynamiczny) |

## Skróty klawiszowe

| Skrót | Akcja |
|---|---|
| `SUPER + Return` | terminal (kitty) |
| `SUPER + R` | launcher (wofi, pełna lista aplikacji) |
| `SUPER + E` | pliki (dolphin) |
| `SUPER + B` | przeglądarka (firefox) |
| `SUPER + K` | ściągawka skrótów |
| `SUPER + W` | menu tapet |
| `SUPER + SHIFT + V` | historia schowka |
| `SUPER + SHIFT + A` | panel audio (pavucontrol) |
| `SUPER + SHIFT + N` | panel sieci (nm-connection-editor) |
| `SUPER + SHIFT + C` | color picker (hyprpicker) |
| `SUPER + SHIFT + R` | nagrywanie start/stop |
| `SUPER + SHIFT + I` | doctor.sh |
| `SUPER + L` | blokada |
| `SUPER + Escape` | menu zasilania |
| `SUPER + SHIFT + Q` | wylogowanie (hyprshutdown) |
| `SUPER + Q` | zamknij okno |
| `SUPER + V` | pływające / kafel |
| `SUPER + P` | pseudotile |
| `SUPER + J` | togglesplit |
| `SUPER + F` | fullscreen |
| `SUPER + SHIFT + F` | maximize |
| `SUPER + C` | wycentruj okno |
| `SUPER + SHIFT + P` | pin |
| `SUPER + strzałki` | fokus |
| `SUPER + SHIFT + strzałki` | przesuń okno |
| `SUPER + CTRL + strzałki` | zamień okna |
| `SUPER + ALT + strzałki` | zmień rozmiar |
| `SUPER + LPM / PPM` | przeciąganie / rozmiar |
| `SUPER + 1…0` | workspace 1–10 |
| `SUPER + SHIFT + 1…0` | przenieś okno na workspace |
| `SUPER + Tab` | poprzedni workspace |
| `SUPER + S` | scratchpad |
| `SUPER + CTRL + S` | przenieś okno na scratchpad |
| `SUPER + scroll` | poprzedni / następny workspace |
| `SUPER + , / .` | fokus na monitor 1 / 2 |
| `SUPER + SHIFT + , / .` | przenieś okno na monitor 1 / 2 |
| `SUPER + N` | filtr nocny |
| `XF86Audio↑ / ↓` | głośność (OSD) |
| `XF86AudioMute` | wycisz |
| `XF86AudioMicMute` | wycisz mikrofon |
| `XF86AudioPlay/Next/Prev` | odtwarzacz |
| `XF86MonBrightness↑ / ↓` | jasność (DDC/CI) |
| `SUPER + SHIFT + = / -` | jasność (DDC/CI) |
| `SUPER + SHIFT + S` | zrzut obszaru + swappy |
| `SUPER + SHIFT + W` | zrzut okna + swappy |
| `Print` | cały ekran |
| `SUPER + Print` | aktywny monitor |
| `SHIFT + Print` | obszar (szybko) |
| `ALT + Print` | okno (szybko) |

## Tapety

- Folder: `WALLPAPER_DIR` (domyślnie `~/Obrazy/tapety`), formaty jpg/jpeg/png/webp.
- `SUPER + W` — menu: losowa tapeta albo wybór pliku.
- Przy starcie przywracana jest ostatnia tapeta; co 30 min losowana nowa.
- Stan: `~/.cache/hypr/wallpaper`.
- Interwał: `WALLPAPER_INTERVAL` (sekundy).

## Autostart (przykład)

`config/hypr/scripts/autostart-apps.sh` wykrywa aplikacje i uruchamia je,
a reguły `workspace` przypisują okna:

| Aplikacja | Workspace |
|---|---|
| Vesktop | 6 |
| Spotify | 2 |
| Steam | 3 |

Dostosuj skrypt i reguły do swoich aplikacji.

## Blokada i wygaszanie

`hypridle` ma `condition_cmd = can-idle.sh`: ekran nie gaśnie, gdy gra
dźwięk, aktywny jest mikrofon (rozmowa) albo jest pełnoekranowe okno.
Po ustaniu warunku blokada/DPMS wracają w ciągu 15 s.

## Rozwiązywanie problemów

```bash
hyprctl configerrors     # błędy konfiguracji
hyprctl monitors         # stan monitorów
```

- `SUPER + SHIFT + I` uruchamia `doctor.sh` (sesja, monitory, procesy,
  komendy, czcionka, portale, DDC/CI).
- NVIDIA: wymagane `nvidia_drm.modeset=1`; env są w `hyprland.lua`.
- Waybar wstaje w pętli auto-restart; po zmianie configu wystarczy
  `pkill waybar`.
- Brakujące pakiety AUR (Arch): `hyprshutdown`, `hyprland-guiutils`, `swayosd`.

## Rollback

```bash
./uninstall.sh
```

Przywraca ostatni backup konfiguracji. Na Fedorze opcjonalnie usuwa też
pakiety i COPR; na Archu zostawia pakiety, przywracając tylko configi.

## Licencja

Konfiguracje: MIT — patrz [LICENSE](LICENSE).
Czcionka JetBrainsMono Nerd Font: OFL (`assets/fonts/OFL.txt`).

ASCII dinozaur w powitaniu: geometryczny rysunek w stylu z referencji;
`dragon.txt` (klasyk „sjm”) zostaje jako alternatywa.
