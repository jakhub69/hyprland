# Hyprland 0.57 — dotfiles

Kompletny setup Hyprlanda z konfiguracją w **Lua**: Waybar z trayem, wofi,
autohide dock, blur i przezroczystość, tapety z rotacją, OSD, menu zasilania,
zrzuty ekranu, nagrywanie i ściągawka skrótów. Instalatory dla **Fedory**
i **Archa**.

![Podgląd](docs/desktop.png)

Więcej: [ściągawka skrótów](docs/keybinds.png) · [menu zasilania](docs/power-menu.png) · [powitanie](docs/greeting.png)

## Funkcje

- Hyprland **0.57+** z konfiguracją Lua (`hyprland.lua`)
- Waybar: rzymskie workspace'y, **nazwa okna z focusem na danym monitorze**,
  MPRIS, CPU/RAM, pogoda, wskaźnik nagrywania, tray, powiadomienia, data,
  dostępne aktualizacje pacmana
- dock **nwg-dock-hyprland**: wysuwa się po najechaniu na dolną krawędź,
  pinowanie aplikacji (prawy przycisk) i launcher
- wofi: launcher aplikacji, **command palette** z prefiksami, historia
  schowka z podglądem obrazów, kalendarz, pogoda, centrum powiadomień,
  menu zasilania i tapet; ikony aplikacji, przezroczystość i blur
- blur + przezroczystość: nieaktywne okna, terminal oraz warstwy Waybar,
  wofi, dunst i dock
- spójny ciemny motyw **GTK3/GTK4** („warm stone”) dopasowany do palety
  Hyprlanda; Qt korzysta z motywu GTK (`QT_QPA_PLATFORMTHEME=gtk3`)
- tapety z folderu, losowa rotacja i menu wyboru
- OSD głośności (SwayOSD), jasność DDC/CI, filtr nocny (hyprsunset)
- blokada i wygaszanie z warunkami: dźwięk, mikrofon, fullscreen
- zrzuty ekranu (grim + swappy), OCR zaznaczonego obszaru (tesseract)
  i nagrywanie (wf-recorder) z wyborem monitora/regionu oraz audio
- **hyprscreenshot** pod `SUPER+SHIFT+S`: zaznaczanie obszaru, adnotacje,
  kopiuj/zapisz (hyprtoolkit) i **OCR tekstu w zaznaczeniu** (`--ocr`,
  kopiowanie rozpoznanego tekstu)
- **bateria headsetu** w Waybar (`headsetcontrol`): ikona słuchawek + podpis
  `SŁUCH` + procent, stany ładowanie / naładowana / rozładowywanie,
  powiadomienia od 30% w dół
- podstawowe aplikacje: **Nemo** (+fileroller), **imv**, **Loupe**, **mpv**,
  **GNOME Text Editor** oraz `gvfs`/`udisks2`/`ntfs-3g` do podpinania dysków
- **Nemo**: bookmarks Obrazy/Pobrane/Wideo/Dokumenty/Muzyka i polski
  interfejs po instalacji `cinnamon-translations`
- **fastfetch**: config z logo PNG (kitty graphics), gradientowym tytułem,
  separatorem i paletą „warm stone”; helpery Lua w `helpers.lua`
- skróty: `SUPER+D` (dock), `SUPER+K` (ściągawka), `SUPER+SHIFT+I` (diagnostyka)
- instalatory Fedora / Arch, backup configów i rollback

## Wymagania

- Hyprland **0.57+** (konfiguracja Lua; starsze wersje nie wczytają `hyprland.lua`)
- Wayland, PipeWire, polkit, portale XDG
- Opcjonalnie NVIDIA — domyślne zmienne środowiskowe są w `hyprland.lua`;
  dla AMD/Intel usuń sekcję NVIDIA
- Domyślna konfiguracja zakłada dwa monitory (DP-1/DP-2); podmień
  `hl.monitor(...)` i reguły workspace'ów na swój układ
- Dock na Fedorze: x86_64 (gotowa binarka 0.4.11); bez docka reszta
  setupu nadal działa
- `headsetcontrol` (Fedora: COPR `thesapd/headsetcontrol`; Arch: `extra`) —
  opcjonalnie, tylko dla modułu baterii headsetu
- `pacman-contrib` (Arch, opcjonalnie) — daje `checkupdates` dla modułu
  aktualizacji; bez niego `updates.sh` robi świeży sync do bazy tymczasowej
  przez `fakeroot` (bez ruszania systemowej bazy pacmana)
- `fakeroot` — wymagany przez ten fallback (jest w `base-devel`)
- `tesseract` + dane językowe (`tesseract-data-pol`/`tesseract-data-eng`
  na Archu; `tesseract-langpack-pol`/`tesseract-langpack-eng` na Fedorze) —
  opcjonalnie, tylko dla OCR
- `wtype` — opcjonalnie; bez niego emoji z command palette trafia do schowka
  zamiast być wpisywane w aktywne okno
- `fastfetch` — instalowany przez oba instalatory; config i logo są w
  `config/fastfetch/`
- `cinnamon-translations` — opcjonalnie, polskie tłumaczenie Nemo/Cinnamon;
  bez niego interfejs Nemo zostaje po angielsku

## Instalacja

### Fedora

```bash
git clone https://github.com/jakhub69/hyprland.git ~/hyprland-setup
cd ~/hyprland-setup
./install.sh
```

Instalator używa COPR `lionheartp/Hyprland` i `erikreider/swayosd` oraz
pakietów Fedory. Dock **nwg-dock-hyprland 0.4.11** jest instalowany jako
gotowa binarka (x86_64) z archiwum Arch Linuksa do `~/.local/bin` — wersja
z Fedory/COPR (0.3.2) nie obsługuje IPC Hyprlanda 0.57 (Lua). Pobierane
jest ~2,6 MB; binarka jest zgodna ABI z Fedorą (testowane na F45).

### Arch Linux

```bash
git clone https://github.com/jakhub69/hyprland.git ~/hyprland-setup
cd ~/hyprland-setup
./install-arch.sh
```

Instalator najpierw instaluje **yay**, jeśli go nie ma (buduje z AUR:
`base-devel`, `git`, `go`), a dopiero potem pakiety i dotfiles. Pakiety
z AUR to m.in. `hyprshutdown`, `hyprland-guiutils` i `swayosd`. Dock
pochodzi z `extra` (`nwg-dock-hyprland` 0.4.11). Wymaga Hyprland 0.57+.

Oba instalatory:

- robią backup do `~/.config/backup-hyprland-*`,
- kopiują konfiguracje i nadają prawa skryptom,
- kopiują motyw GTK3/GTK4 (`gtk-3.0`, `gtk-4.0`),
- ustawiają domyślne aplikacje (`scripts/set-defaults.sh`),
- ustawiają bookmarks Nemo (`scripts/set-bookmarks.sh`: Obrazy, Pobrane,
  Wideo, Dokumenty, Muzyka),
- instalują tłumaczenia Nemo/Cinnamon (`cinnamon-translations`),
- instalują dock (Fedora: gotowa binarka 0.4.11; Arch: pakiet z `extra`),
- instalują Nemo, imv, Loupe, mpv, GNOME Text Editor, gvfs/udisks2/ntfs-3g,
- instalują fastfetch i kopiują jego config z logo,
- instalują czcionkę JetBrainsMono Nerd Font,
- wyłączają wklejanie middle-click w GTK/Firefox (`gsettings`/`user.js`;
  PRIMARY nie jest czyszczony, bo to psuło zaznaczanie tekstu),
- sprawdzają konfigurację Hyprlanda.

Po instalacji wyloguj się i wybierz sesję **Hyprland** w swoim display
managerze.

## Struktura

```
config/hypr/       hyprland.lua, hyprpaper, hyprlock, hypridle,
                   hyprsunset, scripts/
config/waybar/     config.jsonc, style.css, scripts/ (updates, headset, weather)
config/kitty/      kitty.conf
config/fastfetch/  config.jsonc, helpers.lua, logo.png
config/fish/       powitanie, prompt, dinosaur.txt
config/wofi/       launcher i menu (ikony, przezroczystość, blur)
config/gtk-3.0/    motyw GTK3 „warm stone”, bookmarks Nemo
config/gtk-4.0/    motyw GTK4/libadwaita
config/nwg-dock-hyprland/  dock: style.css, pinned, images/
config/systemd/    drop-in fumon (opóźnienie monitora failed units)
config/dunst/      powiadomienia
config/swayosd/    OSD
config/swappy/     edytor zrzutów
install.sh         instalator Fedora
install-arch.sh    instalator Arch Linux
uninstall.sh       rollback configów
scripts/           czcionki, hyprscreenshot, domyślne aplikacje itd.
docs/              zrzuty do README
```

## Konfiguracja

- **Monitory:** `hl.monitor(...)` w `hyprland.lua`.
- **Wygląd:** `general.gaps_*`, `decoration.rounding`,
  `decoration.blur`, `decoration.active_opacity` / `inactive_opacity`.
- **Kolory:** `general.col`, `config/waybar/style.css`, `config/kitty/kitty.conf`,
  `config/gtk-3.0/gtk.css`, `config/gtk-4.0/gtk.css`.
- **Motyw GTK/Qt:** `config/gtk-3.0/` i `config/gtk-4.0/` (ciemny Adwaita +
  paleta „warm stone”); Qt dostaje `QT_QPA_PLATFORMTHEME=gtk3` i dziedziczy
  motyw GTK. Wymaga restartu aplikacji po zmianie.
- **Nemo — kategorie:** `config/gtk-3.0/bookmarks` dodaje Obrazy, Pobrane,
  Wideo, Dokumenty i Muzykę do panelu Miejsca. `scripts/set-bookmarks.sh`
  generuje je z katalogów XDG (`xdg-user-dirs`), więc działają też po
  zmianie nazw folderów. Po zmianie zrestartuj Nemo (`nemo -q; nemo`).
  Polski interfejs: `cinnamon-translations` + `LANG=pl_PL.UTF-8`
  (ustawione w `hyprland.lua`).
- **Blur warstw:** `hl.layer_rule(...)` w `hyprland.lua` dla namespace'ów
  `waybar`, `notifications` (dunst), `wofi` i `nwg-dock`; tła tych warstw
  muszą być półprzezroczyste.
- **Aktualizacje:** `config/waybar/scripts/updates.sh` (moduł
  `custom/updates`) używa `checkupdates`, a bez niego robi świeży sync
  do tymczasowej bazy (`fakeroot` + `pacman -Sy --dbpath`) i porównuje
  przez `pacman -Qu --dbpath`. Dzięki temu nie trzeba ręcznie robić `-Sy`.
  Klik otwiera listę pakietów w kitty; przy zerze moduł jest ukryty.
- **Command palette:** `~/.config/hypr/scripts/launcher.sh` pod `SUPER + R`.
  Prefiksy: `= wyrażenie` (kalkulator), `? fraza` (sieć), `/ nazwa`
  (pliki), `> komenda`, `: emoji`, `@` schowek, `#` okna, `!` OCR.
  Puste pole pokazuje listę akcji: aplikacje, pliki, schowek, okna,
  zrzut/OCR, nagrywanie, kalendarz, pogoda, powiadomienia, tapeta, zasilanie.
- **Schowek:** `~/.config/hypr/scripts/clipboard.sh` (`SUPER + SHIFT + V`).
  Wpisy tekstowe pokazują początek tekstu, obrazy — miniaturkę w wofi.
  Cache miniatur: `~/.cache/hypr/clipboard`; limit wpisów:
  `CLIPBOARD_LIMIT` (domyślnie 80).
- **Kalendarz i pogoda:** klik w datę w Waybarze otwiera
  `calendar.sh` (`cal -3`). Moduł `custom/weather` używa `wttr.in` i cache
  w `~/.cache/hypr/weather-*.json`; lokalizacja: `WEATHER_LOCATION`
  (domyślnie auto po IP), TTL: `WEATHER_TTL` (domyślnie 900 s).
  Klik w pogodę otwiera pełną prognozę w kitty.
  Aby ustawić miasto, wpisz je do `~/.config/hypr/weather-location`
  (jedna linia, np. `Gliwice`). Alternatywnie ustaw env
  `WEATHER_LOCATION`, ale w już działającej sesji Waybar może dziedziczyć
  stare środowisko z pętli autostartu — plik jest pewniejszy.
  Po zmianie: `pkill -x waybar` (albo poczekaj na interval).
  Do testu: `WEATHER_LOCATION=Gliwice weather.sh`.
  Cache jest osobny dla każdej lokalizacji, więc zmiana miasta od razu
  pobiera nowe dane (stare pliki `weather-*.json` można usunąć).
- **Centrum powiadomień:** `notifications-center.sh` pod
  `SUPER + SHIFT + M` oraz klik w ikonę dzwonka. Historia Dunsta,
  wstrzymanie/wznowienie, czyszczenie, zamykanie i kopiowanie wpisu.
  PPM na dzwonku zamyka wszystkie, MPM przełącza pauzę.
- **Nagrywanie:** `record.sh` pod `SUPER + SHIFT + R` — menu wyboru
  monitora/regionu i audio (system/mikrofon/brak), stop przez drugie
  naciśnięcie lub klik we wskaźnik `REC` w Waybarze. PPM na wskaźniku
  wstrzymuje/wznawia proces. Pliki: `~/Videos/Screencasts`; FPS:
  `REC_FPS` (domyślnie 60).
- **OCR:** `screenshot.sh ocr` (`SUPER + SHIFT + O`) — zaznacz obszar,
  `tesseract` rozpozna tekst i skopiuje go do schowka. Języki:
  `OCR_LANG` (domyślnie `pol+eng`, z fallbackiem na `eng`).
- **Dock:** `config/hypr/scripts/dock.sh` (pozycja, rozmiar ikon, monitor
  przez `-o`); binarka w `~/.local/bin/nwg-dock-hyprland`, dane w
  `~/.local/share/nwg-dock-hyprland`. Pinowanie: prawy klik na ikonie
  działającej aplikacji → *Pin*; prawy klik na przypiętej → *Unpin*. Lista:
  `~/.cache/nwg-dock-pinned` (domyślnie kitty, Firefox, Nemo).
  `SUPER + D` pokazuje/ukrywa dock.
- **Headset:** `config/waybar/scripts/headset.sh` — `headsetcontrol -b -o json`
  i moduł `custom/headset`; klasy CSS: `full`, `charging`, `discharging`, `low`.
- **Tray:** moduł `tray` w Waybar (ikony StatusNotifierItem: Steam,
  Discord/Vesktop, Spotify, Telegram itd.). Waybar wymaga
  `libdbusmenu-gtk3`, instalowanego jako zależność. Waybar rysuje pasek
  na każdym monitorze, więc tray jest widoczny na obu; jeśli ma być tylko
  na głównym, trzeba rozdzielić Waybar na dwie instancje.
- **Skróty:** `hl.bind(...)` w `hyprland.lua`.
- **Autostart:** `~/.config/hypr/scripts/autostart-apps.sh` (przykład:
  Vesktop, Spotify, Steam) + reguły `workspace` w `hyprland.lua`.
- **Tapety:** `WALLPAPER_DIR` (domyślnie `~/Obrazy/tapety`), menu pod `SUPER+W`.
- **Filtr nocny:** `config/hypr/hyprsunset.conf`.
- **OSD / audio:** SwayOSD, `pavucontrol`.
- **Zrzuty / nagrywanie:** `config/hypr/scripts/screenshot.sh`, `record.sh`
  i `scripts/install-hyprscreenshot.sh`.
- **Nazwa okna w Waybar:** wbudowany `hyprland/window` z
  `separate-outputs: true` pokazuje tytuł okna z focusem na monitorze,
  na którym jest pasek; gdy monitor jest pusty, wyświetla `~`.
- **Fastfetch:** `config/fastfetch/config.jsonc` + `helpers.lua`; logo
  podmieniasz w `~/.config/fastfetch/logo.png`, a config wczytuje je przez
  kitty graphics (`type = "kitty"`). Gradienty i linie rysuje `helpers.lua`.
  Uruchom `fastfetch`, żeby zobaczyć efekt. Config ma absolutną ścieżkę
  `preload` do `/home/jj/.config/fastfetch/helpers.lua` — na innym koncie
  trzeba ją podmienić.
- **Domyślne aplikacje:** `scripts/set-defaults.sh` ustawia w
  `~/.config/mimeapps.list`: Loupe (obrazy), mpv (wideo), Nemo (foldery,
  także „pokaż w folderze” z przeglądarek), File Roller (archiwa),
  GNOME Text Editor (tekst). Uruchom ponownie ten skrypt po zmianie
  preferencji.
- **Prompt fish:** `config/fish/functions/fish_prompt.fish` — pełna ścieżka,
  gałąź git i znacznik zmian; prawy prompt pokazuje `user@host · godzina`.
  Kolory w `config/fish/config.fish`.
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
| Blur warstw | Waybar, wofi, dunst i dock (`hl.layer_rule`) |
| Przezroczystość | Waybar `0.70`, wofi `0.74`, dock `#box` `0.74`, dunst `18%`; nieaktywne okna `0.8`, kitty `0.65` |
| Pasek | 34 px, `rgba(26,25,23,0.70)`, tekst `#dad9d7`, akcent `#c14a42` |
| Dock | nwg-dock-hyprland, autohide, ikony 40 px, tło `#box` `rgba(26,25,23,0.74)` |
| Tray | moduł Waybar `tray`, ikony 16 px |
| Headset | Waybar `custom/headset`, ikona słuchawek + `SŁUCH` + %, stany full/charging/discharging/low |
| Terminal | kitty, JetBrainsMono Nerd Font Mono 11.5, padding 10 |
| Prompt | `╭─ ścieżka + git` / `╰─❯`; po prawej `user@host · HH:MM` |

## Skróty klawiszowe

| Skrót | Akcja |
|---|---|
| `SUPER + Return` | terminal (kitty) |
| `SUPER + R` | command palette (aplikacje + prefiksy `= ? / > : @ # !`) |
| `SUPER + D` | dock — pokaż/ukryj |
| `SUPER + E` | pliki (Nemo) |
| `SUPER + B` | przeglądarka (firefox) |
| `SUPER + K` | ściągawka skrótów |
| `SUPER + W` | menu tapet |
| `SUPER + SHIFT + V` | historia schowka (podgląd obrazów) |
| `SUPER + SHIFT + A` | panel audio (pavucontrol) |
| `SUPER + SHIFT + N` | panel sieci (nm-connection-editor) |
| `SUPER + SHIFT + C` | color picker (hyprpicker) |
| `SUPER + SHIFT + R` | nagrywanie: menu / stop |
| `SUPER + SHIFT + O` | OCR zaznaczonego obszaru (do schowka) |
| `SUPER + SHIFT + D` | kalendarz |
| `SUPER + SHIFT + M` | centrum powiadomień |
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
| `SUPER + SHIFT + S` | zrzut obszaru — hyprscreenshot (adnotacje + OCR tekstu) |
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

## hyprscreenshot

`SUPER+SHIFT+S` uruchamia
[hyprscreenshot](https://github.com/hyprwm/hyprscreenshot) — samodzielną
aplikację na hyprtoolkit (to **nie** plugin Hyprlanda). Pozwala zaznaczyć
obszar, dodać adnotacje, wybrać Copy / Save / Copy and save oraz
**skopiować tekst** rozpoznany w zaznaczeniu (przycisk kopiowania w ramce OCR).

- Zapis: `~/Pictures/Screenshots` (skrypt przekazuje `-o`).
- OCR: skrypt dodaje `--ocr "$OCR_LANG"` (domyślnie `pol+eng`, jak
  `screenshot.sh ocr`). Wymaga `tesseract` + danych językowych; bez nich
  hyprscreenshot działa normalnie, tylko bez OCR. Dostępne języki są
  filtrowane po `tesseract --list-langs`, żeby `--ocr` nie wywalił startu.
  Kopiowanie tekstu używa `wl-copy`, więc potrzebny jest `wl-clipboard`.
- Budowa/aktualizacja: `./scripts/install-hyprscreenshot.sh`.
- Wymaga hyprtoolkit z obsługą screencopy. Od **0.8.0** systemowy pakiet
  (Arch) ma `Screencopy.hpp`, więc skrypt buduje tylko hyprscreenshot
  przeciwko systemowi — bez lokalnej biblioteki i bez RPATH. Na starszych
  systemach (np. Fedora COPR 0.7.0) fallback buduje **hyprtoolkit master**
  do `~/.local` (lib64 + RPATH), nie ruszając systemowego.
- Skrypt pobiera **najnowszy commit `main`** hyprscreenshot (a w fallbacku
  także hyprtoolkit) bez pinowania; cache jest kluczowany hashem commita.
- Zależności buildu instaluje skrypt (Fedora/Arch).
- Fallback: gdy binarki brak albo zakończy się błędem (np. segfault),
  klawisz uruchamia stary `screenshot.sh region-edit` (swappy).
  Anulowanie hyprscreenshot (Esc) nie uruchamia fallbacku.

## Bateria headsetu

Waybar pokazuje status baterii bezprzewodowego headsetu przez
`headsetcontrol` (np. SteelSeries Arctis Nova 7). Moduł `custom/headset`
odświeża się co 30 s: **ikona słuchawek + podpis `SŁUCH` + procent**
(żeby nie wyglądało to jak suwak głośności ani bateria laptopa),
a tooltip zawiera nazwę urządzenia i stan:

- **Ładowanie** — żółty, dodatkowo ikona błyskawicy,
- **Naładowana** — zielony (100% lub status `BATTERY_FULL`),
- **Rozładowywanie** — biały,
- **low** — czerwony, gdy poziom spadnie do ≤15%.

Powiadomienia (Dunst) wysyłane są przy **30%, 20%, 10% i 5%**, tylko podczas
rozładowywania. Kolejne progi nie powtarzają się; stan jest w
`~/.cache/hypr/headset-battery`. Ładowanie/pełna bateria resetuje licznik.

Gdy headset jest wyłączony/rozłączony, moduł znika. Test:

```bash
headsetcontrol -b -o json
~/.config/waybar/scripts/headset.sh
```

## Dock

![Dock](docs/dock.png)

`nwg-dock-hyprland` startuje z autostartu w trybie `-d` (auto-hide).
Najedź myszką na dolną krawędź ekranu — dock się wysunie; po zjechaniu
schowa się po sekundzie. `SUPER + D` pokazuje/ukrywa go ręcznie.

- **Dodanie aplikacji:** uruchom ją, potem prawy klik na jej ikonie
  w docku → *Pin*. Ikona zostaje na stałe.
- **Usunięcie:** prawy klik na przypiętej ikonie → *Unpin*.
- **Lista przypiętych:** `~/.cache/nwg-dock-pinned` — jedna nazwa
  `.desktop` bez rozszerzenia na linię (np. `org.mozilla.firefox`).
- **Launcher:** przycisk na końcu docka otwiera wofi.
- **Monitor:** domyślnie hotspoty są na wszystkich wyjściach; aby
  ograniczyć dock do jednego, dodaj `-o DP-1` w `dock.sh`.

## Autostart (przykład)

`config/hypr/scripts/autostart-apps.sh` wykrywa aplikacje i uruchamia je,
a reguły `workspace` przypisują okna:

| Aplikacja | Workspace |
|---|---|
| Vesktop | 6 |
| Spotify | 2 |
| Steam | 3 |
| OpenMouse Desktop | 9 |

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
- Dock nie wstaje: sprawdź `~/.local/bin/nwg-dock-hyprland` (Fedora)
  albo `pacman -Q nwg-dock-hyprland` (Arch); uruchom ręcznie
  `~/.config/hypr/scripts/dock.sh`.
- Tray jest pusty: aplikacja musi wspierać SNI/AppIndicator. Sprawdź
  `busctl --user list | grep -i StatusNotifier`.
- Bateria headsetu się nie pokazuje: sprawdź `headsetcontrol -b -o json`;
  moduł znika, gdy headset jest wyłączony lub urządzenie nie jest wspierane.
- Po wylogowaniu/zalogowaniu `fumon` (uwsm) może zgłosić chwilowo
  failed portale (`xdg-desktop-portal-*`). To nie błąd setupu — portale
  restartują się same. Drop-in
  `config/systemd/user/fumon.service.d/10-delay.conf` opóźnia sprawdzenie
  o 8 s. `plasma-kactivitymanagerd` to pozostałość po KDE; w Hyprlandzie
  nie jest potrzebny i jest czyszczony przy starcie.
- `hyprscreenshot` nie startuje po `pacman -Syu` z błędem typu
  `libhyprgraphics.so.6: cannot open shared object file`: stara binarka
  była zlinkowana z hyprtoolkit/hyprgraphics 0.7.x, a system podbił
  soname (hyprtoolkit `.so.8`, hyprgraphics `.so.7`). Przeinstaluj
  `./scripts/install-hyprscreenshot.sh` — od hyprtoolkit 0.8.0 skrypt
  buduje już wprost przeciwko systemowi (bez RPATH do `~/.local/lib64`).
  Sprawdź: `ldd ~/.local/bin/hyprscreenshot | grep -i 'not found'`.
- „Krzaczki” (□) w nickach/tekstach CJK w Steam: Arch nie ma czcionek
  CJK domyślnie. Doinstaluj `noto-fonts-cjk` (albo `wqy-zenhei`, jeśli
  chodzi tylko o chiński) i zrestartuj Steam — wtedy fontconfig w
  kontenerze Steam zobaczy nowe czcionki.
- Brakujące pakiety AUR (Arch): `hyprshutdown`, `hyprland-guiutils`, `swayosd`.

## Rollback

```bash
./uninstall.sh
```

Przywraca ostatni backup konfiguracji. Na Fedorze opcjonalnie usuwa też
pakiety, COPR i lokalną binarkę docka; na Archu zostawia pakiety,
przywracając tylko configi.

## Licencja

Konfiguracje: MIT — patrz [LICENSE](LICENSE).
Czcionka JetBrainsMono Nerd Font: OFL (`assets/fonts/OFL.txt`).
Dock: [nwg-dock-hyprland](https://github.com/nwg-piotr/nwg-dock-hyprland) (MIT);
binarka 0.4.11 pochodzi z pakietu Arch Linux.

ASCII dinozaur w powitaniu: geometryczny rysunek w stylu z referencji;
`dragon.txt` (klasyk „sjm”) zostaje jako alternatywa.
