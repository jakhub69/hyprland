# AGENTS.md

## What this repo is

- Dotfiles for **Hyprland 0.57+ on Arch** (there is also a Fedora installer). The repo is named `hyprland`, but it does **not** contain Hyprland source code.
- `config/<app>/` mirrors `~/.config/<app>/`; installers **copy** files, not symlink them. Editing the repo does not change the running session until the file is copied to `~/.config` and the app is reloaded.
- Target machine: Ryzen 7 5700X3D + RTX 4070, two 2560x1440 monitors (DP-1 280 Hz, DP-2 165 Hz). `config/hypr/hyprland.lua` contains NVIDIA env vars and monitor modes — do not “fix” them without hardware context.

## Workflow rules

- Do **not** run `install-arch.sh` / `install.sh` just to preview a change. They install packages with `sudo` and overwrite `~/.config` (after making a backup). Copy the changed file to `~/.config/...` and reload instead.
- On Arch use `./install-arch.sh`. **`make install` runs the Fedora installer** (`install.sh`) and fails on this machine.
- Do not commit or push unless explicitly asked; the user usually previews deployed changes first.
- When adding/removing a config directory, update **both** installers’ backup and copy loops, plus `uninstall.sh`; otherwise it won’t be installed or restored.
- `~/.config` is a copy and can drift from the repo. Diff before assuming the live config matches.

## Verify / reload

- There is no CI, test suite, or build system. Verification is manual against the live Hyprland session plus the Makefile targets below.
- `hyprctl reload` — reload the Lua config (keybinds, layer rules, env for newly spawned processes).
- `hyprctl configerrors` — must be empty.
- `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua` — parse check.
- `make doctor` — live checks (monitors, processes, portals, fonts, DDC/CI).
- `make lint` only syntax-checks `install.sh`, `uninstall.sh`, and hypr/waybar scripts. It does **not** check `install-arch.sh`, fish, Lua, or CSS. Also run:
  - `bash -n install-arch.sh`
  - `fish -n config/fish/config.fish config/fish/functions/*.fish`
  - `jq empty config/waybar/config.jsonc`
- Reload apps: `pkill -x waybar` (the autostart loop restarts it), `dunstctl reload`, restart dock (kill `nwg-dock-hyprland`, then run `~/.config/hypr/scripts/dock.sh`). Wofi reads CSS on launch; fish prompt changes require a new shell (`exec fish`).
- After changing MIME defaults, run `./scripts/set-defaults.sh` (it writes `~/.config/mimeapps.list`).

## Conventions

- README and config comments are **Polish**; commit messages are short English imperatives (`Fix ...`, `Add ...`, `Update ...`).
- The palette is duplicated across Hyprland/Waybar/wofi/dunst/dock/GTK/kitty; there is no central theme source. Keep values consistent:
  - bg `#1a1917`, surface `#22201e`, border `#3b3736`
  - accent brick `#b3554a` / `#6c423b`, gold `#d6b36a`
  - green `#8fbf6f`, red `#d9705f`, text `#dad9d7`
- `.gitignore` excludes downloaded fonts and zips; don’t commit them.

## Gotchas

### Hyprland

- 0.57 uses **Lua only**; there are no `.conf` files. Use `hl.bind`, `hl.dsp.*`, `hl.window_rule`, and `hl.layer_rule` (e.g. `hl.layer_rule({ match = { namespace = "wofi" }, blur = true })`).
- Layer blur is configured for `waybar`, `notifications` (dunst), `wofi`, and `nwg-dock`. Their backgrounds must stay semi-transparent, otherwise blur is invisible.

### GTK / layer apps

- **Never add generic `window.background` or `.background` rules to `config/gtk-3.0/gtk.css`.** User CSS has higher priority than wofi/dock app CSS and forces opaque backgrounds, breaking their transparency and blur. Scope Nemo rules to `NemoWindow`/`.nemo-window`.
- In `gtk-3.0/gtk.css`, `.view` must stay `background-color: transparent`. An opaque `.view` makes Nemo’s drag-selection rectangle opaque and hides the icons inside. Selection styling lives in `.view:selected` and `.rubberband`.
- Nemo uses `GtkNotebook` for tabs; Adwaita’s default notebook/tab background shows up as grey only when a second tab appears. Keep the scoped `NemoWindow notebook` / `.nemo-window notebook` rules in `gtk-3.0/gtk.css`.
- Use `gtk-theme-name=Adwaita` + `gtk-application-prefer-dark-theme=1`; `Adwaita-dark` is not available as a theme directory here and can fall back to light.
- Wofi’s top-level CSS id is **`#window`**, not `window`; `#outer-box`, `#scroll`, and `#inner-box` need transparent backgrounds. Keep it in layer-shell mode (no `normal_window`).
- nwg-dock draws its background on **`#box`**; `window` must stay transparent for blur to work.
- `GTK_THEME=Adwaita:dark` and `QT_QPA_PLATFORMTHEME=gtk3` are set in `hyprland.lua`, fish, and the D-Bus/systemd env; keep them in sync when changing theming.

### Waybar updates

- `config/waybar/scripts/updates.sh` must refresh the pacman sync DB itself. Plain `pacman -Qu` reads a stale DB and only shows updates after the user runs `pacman -Sy`.
- It uses `checkupdates` when installed, otherwise `fakeroot -- pacman -Sy --dbpath <temp>` (system DB untouched) + `pacman -Qu --dbpath`. The click action calls `updates.sh list`; preserve this path. `config/waybar/config.jsonc` uses `interval: 3600`; the clock uses `interval: 1`.

### hyprscreenshot

- `scripts/install-hyprscreenshot.sh` builds against the system hyprtoolkit when it is >= 0.8.0 and has `Screencopy.hpp` (Arch does). Older systems fall back to building hyprtoolkit master into `~/.local/lib64` with forced `CMAKE_INSTALL_LIBDIR=lib64` + RPATH; keep that fallback. A hyprtoolkit/hyprgraphics soname bump (0.8.0 → `libhyprtoolkit.so.8`, `libhyprgraphics.so.7`) breaks an older local build with `libhyprgraphics.so.6: not found`; rerun the script then.
- `SUPER+SHIFT+S` runs `~/.config/hypr/scripts/screenshot.sh hypr`, which prefers `~/.local/bin/hyprscreenshot`, then `PATH`, and passes `--ocr "$OCR_LANG"` (default `pol+eng`, filtered against `tesseract --list-langs`). Keep the fallback to `region-edit`/swappy for a missing/failing binary; hyprscreenshot exits 0 on cancel, so the fallback must not fire on Esc.

## Entry points

- `config/hypr/hyprland.lua` — env, monitors, appearance, rules, keybinds, autostart.
- `config/hypr/scripts/` — command palette (`launcher.sh`), clipboard z podglądem, nagrywanie (`record.sh`), OCR (`screenshot.sh ocr` / `screenshot.sh hypr`), kalendarz i centrum powiadomień.
- `config/waybar/{config.jsonc,style.css,scripts/}` — bar modules; `hyprland/window` (per output), `custom/updates`, `custom/date`, `custom/headset`, `custom/weather`, `custom/recording`.
- `config/wofi/`, `config/nwg-dock-hyprland/`, `config/dunst/`, `config/gtk-3.0/`, `config/gtk-4.0/` — UI/theme.
- `config/fish/{config.fish,functions/}` — prompt + theme env; `config/kitty/`.
- `config/fastfetch/{config.jsonc,helpers.lua,logo.png}` — fastfetch z logo (kitty graphics).
- `install-arch.sh` / `install.sh` / `uninstall.sh`; `scripts/{install-fonts,install-hyprscreenshot,set-defaults,set-bookmarks}.sh`.