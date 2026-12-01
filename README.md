# Hyprland 0.57 — Fedora 45 · Ryzen 7 5700X3D · RTX 4070

Kompletny setup Hyprlanda na bazie referencji: płaskie ciemne tło,
cienkie ramki, zaokrąglone rogi, blur i przezroczystość, minimalny pasek z
rzymskimi workspace'ami, fish z powitaniem i geometrycznym dinozaurem ASCII.

![Podgląd](docs/preview.png)

Więcej: [ściągawka skrótów](docs/keybinds.png) · [menu zasilania](docs/power-menu.png)

> Repozytorium gotowe do wypchnięcia na GitHuba. Instalacja: `./install.sh`.

---

## Sprzęt wykryty

| Element | Wartość |
|---|---|
| CPU | AMD Ryzen 7 5700X3D (8C/16T) |
| GPU | NVIDIA GeForce RTX 4070, sterownik 620.73.04 |
| Monitory | DP-1: 2560×1440@279.96 (lewy), DP-2: 2560×1440@165.00 (prawy) |
| System | Fedora 45, KDE Plasma, Wayland, `nvidia_drm.modeset=1` |
| Menedżer logowania | Plasma Login Manager |

## Co zostanie zainstalowane

**COPR `lionheartp/Hyprland`** (repo zbudowane dla F45):

- `hyprland` 0.57.2 (konfiguracja **Lua** — od 0.57 `.conf` nie jest już czytany)
- `hyprpaper`, `hyprlock`, `hypridle`, `hyprsunset`
- `hyprshutdown` (grzeczne wylogowanie), `hyprpicker`
- `hyprland-guiutils`, `hyprpolkitagent`, `xdg-desktop-portal-hyprland`

**COPR `erikreider/swayosd`:**

- `swayosd` — OSD głośności / wyciszenia / odtwarzacza

**Fedora:**

- `waybar`, `kitty`, `fish`, `playerctl`
- `grim`, `slurp`, `wl-clipboard`, `jq`, `swappy` (zrzuty ekranu + adnotacje)
- `wf-recorder` (nagrywanie ekranu)
- `cliphist` + `wofi` (launcher aplikacji i historia schowka)
- `pavucontrol` (panel audio), `nm-connection-editor` (panel sieci)
- `ddcutil` (jasność monitorów po DDC/CI)
- `dunst` (powiadomienia)
- `xdg-desktop-portal-gtk`

**Czcionka:** JetBrainsMono Nerd Font → `~/.local/share/fonts` (bez sudo).
Pliki `.ttf` nie są w repo — `scripts/install-fonts.sh` bierze je lokalnie
z `assets/fonts/`, a jeśli ich nie ma, pobiera oficjalne wydanie Nerd Fonts.

## Co zostanie zmienione

```
~/.config/hypr/          hyprland.lua, hyprpaper.conf, hyprlock.conf,
                         hypridle.conf, wallpaper.png, scripts/
~/.config/waybar/        config.jsonc, style.css, scripts/
~/.config/kitty/         kitty.conf
~/.config/fish/          config.fish, functions/, greeting.py, dinosaur.txt
~/.config/dunst/         dunstrc
~/.config/wofi/          config, style.css (wybór schowka)
~/.config/swayosd/       config.toml, style.css (OSD)
~/.config/swappy/        config (edytor zrzutów)
```

Przed podmianą istniejące katalogi trafią do
`~/.config/backup-hyprland-RRRRMMDD-GGMMSS/`.

## Instalacja

Z GitHuba:

```bash
git clone https://github.com/TWOJ_USER/hyprland-setup.git ~/hyprland-setup
cd ~/hyprland-setup
./install.sh
```

Lokalnie (tak jak teraz):

```bash
cd ~/hyprland-setup
./install.sh
```

Dostępne też `make install`, `make lint`, `make doctor`.

### Arch Linux

```bash
./install-arch.sh
```

Skrypt używa `pacman` + AUR (`yay`/`paru`) dla `hyprshutdown`,
`hyprland-guiutils` i `swayosd`. Wymaga Hyprland **0.57+** (konfiguracja Lua)
oraz `nvidia_drm.modeset=1` dla NVIDIA.

Potem wyloguj się i wybierz sesję **Hyprland** na ekranie logowania.
KDE zostaje nietknięte — możesz w każdej chwili wrócić do Plasma.

## Wygląd

Na bazie referencji, ale z dodatkami: **gaps, zaokrąglone rogi, blur
i przezroczystość**.

| Ustawienie | Wartość |
|---|---|
| Tło | `#1a1917` (fallback) + tapety z `~/Obrazy/tapety` (losowo, `SUPER+W`) |
| Ramka aktywna | `#6c423b` (przygaszona cegła) |
| Ramka nieaktywna | `#3b3736` |
| Grubość ramki | 2 px |
| Przerwy | `gaps_in = 6`, `gaps_out = 12` |
| Zaokrąglenia | `rounding = 10` |
| Blur | `size = 10`, `passes = 3`, `vibrancy = 0.25` |
| Przezroczystość | nieaktywne `0.8`; kitty `0.65` (reguła `kitty-opacity`) |
| Pasek | 34 px, `#1a1917`, tekst `#dad9d7`, akcent `#c14a42` |
| Workspace'y | I…X (rzymskie), aktywny czerwony |
| Terminal | kitty, JetBrainsMono Nerd Font Mono 11.5, padding 10 |
| Powitanie | gradientowy baner + geometryczny dinozaur ASCII |
| Prompt | `jakub@fedora ➜` (strzałka w kolorze `#b3554a`) |

## Skróty klawiszowe

| Skrót | Akcja |
|---|---|
| `SUPER + Return` | kitty |
| `SUPER + R` | launcher (wofi, pełna lista aplikacji) |
| `SUPER + E` | dolphin |
| `SUPER + B` | firefox |
| `SUPER + Q` | zamknij okno |
| `SUPER + F` | fullscreen |
| `SUPER + SHIFT + F` | maximize |
| `SUPER + V` | pływające / kafel |
| `SUPER + P` | pseudotile |
| `SUPER + J` | togglesplit |
| `SUPER + C` | wycentruj okno |
| `SUPER + strzałki` | fokus |
| `SUPER + SHIFT + strzałki` | przesuń okno |
| `SUPER + CTRL + strzałki` | zamień okna |
| `SUPER + ALT + strzałki` | zmień rozmiar |
| `SUPER + 1…0` | workspace 1–10 |
| `SUPER + SHIFT + 1…0` | przenieś okno na workspace |
| `SUPER + Tab` | poprzedni workspace |
| `SUPER + S` | scratchpad |
| `SUPER + CTRL + S` | przenieś okno na scratchpad |
| `SUPER + K` | ściągawka wszystkich skrótów (less) |
| `SUPER + W` | menu tapet (losowa / wybór z folderu) |
| `SUPER + SHIFT + V` | historia schowka (cliphist + wofi) |
| `SUPER + SHIFT + A` | panel audio (pavucontrol) |
| `SUPER + SHIFT + N` | panel sieci (nm-connection-editor) |
| `SUPER + SHIFT + C` | color picker (hyprpicker) |
| `SUPER + SHIFT + R` | start/stop nagrywania (wf-recorder) |
| `SUPER + SHIFT + I` | doctor.sh — diagnostyka |
| `SUPER + SHIFT + ,` / `.` | przenieś okno na DP-1 / DP-2 |
| `SUPER + N` | filtr nocny (hyprsunset) |
| `XF86MonBrightnessUp/Down` | jasność monitorów (DDC/CI) |
| `SUPER + SHIFT + =` / `-` | jasność monitorów (DDC/CI) |
| `SUPER + L` | blokada |
| `SUPER + Escape` | menu zasilania (blokada / wyloguj / uśpij / restart / wyłącz) |
| `SUPER + SHIFT + Q` | wylogowanie z zamykaniem aplikacji (hyprshutdown) |
| `SUPER + ,` / `.` | fokus na DP-1 / DP-2 |
| `SUPER + SHIFT + S` | zrzut obszaru + swappy (podgląd/adnotacje) |
| `SUPER + SHIFT + W` | zrzut okna + swappy |
| `Print` | cały ekran (szybko, bez edytora) |
| `SUPER + Print` | aktywny monitor (szybko) |
| `SHIFT + Print` | obszar (szybko, bez edytora) |
| `ALT + Print` | okno (szybko, bez edytora) |

## Autostart

Uruchamiane przy starcie Hyprlanda i przypięte do workspace'ów (bez przełączania fokusu):

| Aplikacja | Workspace | Monitor |
|---|---|---|
| Vesktop | 6 | DP-2 (prawy) |
| Spotify | 2 | DP-1 (lewy) |
| Steam | 3 | DP-1 (lewy) |

Aplikacje uruchamia `autostart-apps.sh` — wykrywa Vesktop (PATH lub
`/opt/Vesktop/vesktop`), Spotify (natywny lub Flatpak) i Steam.

## Workspace'y

- **DP-1 (lewy):** 1–5
- **DP-2 (prawy):** 6–10

Każdy pasek pokazuje swoje 5 workspace'ów (I–V na DP-1, VI–X na DP-2).
Etykiety to **czyste cyfry rzymskie** — Waybar mapuje ID 1–20 na I–XX
(`format-icons`), więc nie pojawia się ani numer, ani prefiks monitora.
Jeśli wolisz wszystkie 10 na obu monitorach, ustaw w
`~/.config/waybar/config.jsonc`: `"all-outputs": true` i usuń
`persistent-workspaces`.

## Middle-click

Middle-click **działa normalnie** (linki, autoscroll, gry), ale wklejanie
jest puste. Odpowiada za to strażnik PRIMARY uruchamiany razem z cliphist:

```sh
wl-paste --primary --watch ~/.config/hypr/scripts/clear-primary.sh
```

Gdy tylko pojawi się PRIMARY selection, skrypt ją czyści
(`wl-copy --primary --clear`), więc middle-click nie ma czego wkleić.
Dodatkowo wklejanie jest wyłączone w GTK
(`gtk-enable-primary-paste=false`), kitty (`mouse_map middle ... no-op`)
i Firefoksie (`middlemouse.paste=false`, jeśli istnieje profil).

## Tapety

Folder: `~/Obrazy/tapety` (jpg / jpeg / png / webp).

- `SUPER + W` — menu: „Losowa tapeta” albo wybór konkretnego pliku (wofi).
- Przy starcie przywracana jest ostatnia tapeta; co **30 min** losowana jest nowa.
- Stan: `~/.cache/hypr/wallpaper`. Interwał zmienisz przez
  `WALLPAPER_INTERVAL` (w sekundach) w `wallpaper.sh` / środowisku.
- Zmiana odbywa się przez `hyprctl hyprpaper wallpaper "DP-1,ścieżka"`.

Uwaga: przy `gaps_out = 0` i nieprzezroczystym pasku tapeta jest widoczna
tylko na pustych lub pływających workspace'ach. Jeśli chcesz ją widzieć
zawsze, można dodać kilka pikseli gaps albo przezroczystość paska.

## Idle / wygaszanie

`hypridle` ma `condition_cmd = can-idle.sh` i `condition_retry = 15`.
Jeśli gra dźwięk (aktywne sinki) albo jest pełnoekranowe okno, blokada
i DPMS są odkładane; po ustaniu dźwięku wracają w ciągu 15 s.

## Nagrywanie

`SUPER + SHIFT + R` — start/stop.

- Nagrywa **monitor, który ma focus w chwili startu**: lewy = DP-1,
  prawy = DP-2. Zmiana focusu w trakcie **nie przełącza** nagrania — to
  jeden output, cały monitor 2560×1440.
- Audio: **monitor domyślnego sinka** (dźwięk systemowy, to co słyszysz).
  Mikrofon nie jest nagrywany.
- Powiadomienie przy starcie pokazuje, który monitor i jakie audio.
- Pliki: `~/Videos/Screencasts`.

## Personalizacja

- **Kolory / ramki / gaps:** `~/.config/hypr/hyprland.lua`, sekcja `WYGLĄD`.
- **Monitory / Hz:** `hl.monitor(...)` na górze pliku.
- **Pasek:** `~/.config/waybar/style.css` i `config.jsonc`.
- **Powitanie i dinozaur:** `~/.config/fish/greeting.py` oraz `dinosaur.txt`.
  Możesz podmienić `dinosaur.txt` na dowolną własną grafikę ASCII
  (`dragon.txt` zostaje jako fallback). Zrzut: [docs/greeting.png](docs/greeting.png).
- **Prompt:** `~/.config/fish/functions/fish_prompt.fish`.
- **Wygląd:** `gaps_in = 6`, `gaps_out = 12`, `rounding = 10`;
  blur `10/3/vibrancy 0.25`; nieaktywne `0.8`, kitty `0.65`
  (reguła `kitty-opacity`).
- **Mysz:** `accel_profile = flat`, `force_no_accel = true`, `sensitivity = 0`
  — brak akceleracji; `sensitivity` zmienia tylko prędkość (np. `0.2` szybciej,
  `-0.2` wolniej).
- **Filtr nocny:** `~/.config/hypr/hyprsunset.conf` — 7:00 bez filtra,
  18:00 → 4500 K (łagodny), 21:00 → 3500 K (mocniejszy) do rana.
  Ręczny przełącznik: `SUPER + N`.
- **Jasność DDC/CI:** `config/hypr/scripts/brightness.sh` — działa na obu
  monitorach; sprawdzone: `ddcutil detect` widzi DP-1 i DP-2 bez sudo.
- **VRR:** włączony tylko na DP-1 (`vrr = 1`). DP-2 zostaje bez VRR.
- **Login shell:** pozostaje bash; fish uruchamia się w kitty (`shell fish`).
- **OSD:** głośność/wyciszenie/odtwarzacz przez `swayosd-client`; jasność
  DDC/CI pokazuje pasek postępu w dunst (SwayOSD nie obsługuje DDC).
- **Nagrywanie:** monitor z focusem w chwili startu + dźwięk systemowy;
  szczegóły w sekcji [Nagrywanie](#nagrywanie).
- **Diagnostyka:** `doctor.sh` sprawdza sesję, monitory, procesy, komendy,
  czcionkę, portale i DDC/CI. Uruchomisz go z `SUPER+SHIFT+I`.

Po zmianach: `hyprctl reload` (pasek: `killall waybar; waybar &`).

## Publikacja na GitHub

Repo jest już zainicjalizowane (`main`, pierwszy commit). Ustaw swoje dane
autora i wypchnij:

```bash
cd ~/hyprland-setup
git config user.name "Twoje Imię"
git config user.email "twoj@email"
git commit --amend --reset-author

git remote add origin git@github.com:TWOJ_USER/hyprland-setup.git
git push -u origin main
```

Albo przez GitHub CLI:

```bash
gh repo create hyprland-setup --public --source=. --remote=origin --push
```

## Rollback

```bash
~/hyprland-setup/uninstall.sh
```

Przywraca ostatni backup i (opcjonalnie) usuwa pakiety.

## Uwagi

- Hyprland 0.57 wymaga konfiguracji Lua. Stary `hyprland.conf` nie zadziała.
- NVIDIA: `nvidia_drm.modeset=1` jest już ustawione. Gdyby pojawiły się
  artefakty, w `hyprland.lua` można ustawić `cursor.no_hardware_cursors = 1`.
- 280 Hz na DP-1: tryb ustawiony dokładnie na `2560x1440@279.96`.
  Sprawdź `hyprctl monitors` po zalogowaniu.
- Dinozaur ASCII: geometryczny rysunek z referencji.
  `dragon.txt` (klasyk „sjm”, ascii.co.uk) zostaje jako alternatywa.

## Licencja

Konfiguracje: MIT — patrz [LICENSE](LICENSE).
Czcionka JetBrainsMono Nerd Font: OFL (`assets/fonts/OFL.txt`).
