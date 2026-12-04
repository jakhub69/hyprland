-- ============================================================
--  Hyprland 0.57+  ·  konfiguracja w Lua
--  Fedora 45 · Ryzen 7 5700X3D · RTX 4070
--  DP-1 2560x1440@280 (lewy)  +  DP-2 2560x1440@165 (prawy)
--
--  Ten plik jest ładowany jako ~/.config/hypr/hyprland.lua
--  (od 0.57 Hyprland nie czyta już plików .conf).
-- ============================================================

-------------------------------
--  ZMIENNE / PROGRAMY
-------------------------------
local mainMod  = "SUPER"
local terminal = "kitty"
local menu     = "~/.config/hypr/scripts/launcher.sh"
local fileMgr  = "nemo"
local browser  = "firefox"

-------------------------------
--  ŚRODOWISKO
-------------------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Polski interfejs (m.in. Nemo, o ile zainstalowane są tłumaczenia).
hl.env("LANG", "pl_PL.UTF-8")
hl.env("LANGUAGE", "pl")

-- Wayland dla popularnych toolkitów
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("GTK_THEME", "Adwaita:dark")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- NVIDIA (RTX 4070, sterownik 620.x)
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")

-- Pogoda w Waybarze (wttr.in). Zostaw zakomentowane dla auto po IP.
-- hl.env("WEATHER_LOCATION", "Wrocław")

-------------------------------
--  MONITORY
-------------------------------
-- DP-1: główny, 280 Hz, lewa strona
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@279.96",
    position = "0x0",
    scale    = 1,
    vrr      = 0, -- VRR wyłączony: na DP-1 (280 Hz) powodował migotanie
})

-- DP-2: prawa strona, 165 Hz
hl.monitor({
    output   = "DP-2",
    mode     = "2560x1440@165.00",
    position = "2560x0",
    scale    = 1,
    vrr      = 0,
})

-- cokolwiek zostanie podłączone w przyszłości
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-------------------------------
--  WYGLĄD
-------------------------------
hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = 12,
        border_size = 2,

        col = {
            -- aktywna ramka: przygaszona cegła jak na referencji
            active_border   = "rgba(6c423bff)",
            inactive_border = "rgba(3b3736ff)",
        },

        layout           = "dwindle",
        resize_on_border = true,
        allow_tearing    = false,
    },

    decoration = {
        rounding         = 10,
        rounding_power   = 2,
        active_opacity   = 1.0,
        inactive_opacity = 0.8,

        shadow = { enabled = false },
        blur = {
            enabled  = true,
            size     = 10,
            passes   = 3,
            vibrancy = 0.25,
        },
    },

    animations = { enabled = true },

    dwindle = {
        preserve_split = true,
        force_split    = 2,
    },

    master = {
        new_status = "master",
    },

    misc = {
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        force_default_wallpaper = -1,
        background_color        = "0x1a1917",
        mouse_move_enables_dpms = true,
        focus_on_activate       = true,
    },

    input = {
        kb_layout         = "pl",
        kb_variant        = "",
        kb_model          = "",
        kb_options        = "",
        kb_rules          = "",
        follow_mouse      = 1,

        -- mysz: bez akceleracji (flat); sensitivity 0 = prędkość natywna.
        -- Chcesz szybciej/wolniej? zmień sensitivity np. na 0.2 / -0.2.
        accel_profile     = "flat",
        force_no_accel    = true,
        sensitivity       = 0,

        repeat_rate       = 40,
        repeat_delay      = 250,
        numlock_by_default = false,
    },

    cursor = {
        no_hardware_cursors = 2, -- auto; na NVIDIA bezpieczniej zostawić auto
        no_warps            = false,
    },

    xwayland = {
        force_zero_scaling = false,
    },

    ecosystem = {
        no_donation_nag = true,
        no_update_news  = true,
    },
})

-------------------------------
--  ANIMACJE (szybkie, minimalne)
-------------------------------
hl.curve("quick", { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })
hl.curve("smooth", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })

hl.animation({ leaf = "global",     enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "windows",    enabled = true, speed = 5,  bezier = "smooth" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4,  bezier = "smooth", style = "popin 85%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3,  bezier = "quick",  style = "popin 90%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 5,  bezier = "quick" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4,  bezier = "quick",  style = "fade" })
hl.animation({ leaf = "border",     enabled = true, speed = 5,  bezier = "smooth" })

-------------------------------
--  WORKSPACE'Y (1-5 lewy, 6-10 prawy)
-------------------------------
-- Workspace'y 1-10; etykiety w pasku to czyste cyfry rzymskie (I…X),
-- bez numeru monitora (mapowanie w ~/.config/waybar/config.jsonc).
for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor   = (i <= 5) and "DP-1" or "DP-2",
        default   = (i == 1 or i == 6),
    })
end

-------------------------------
--  REGUŁY OKIEN
-------------------------------
-- Nie pozwól aplikacjom same się maksymalizować
hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Naprawa przeciągania okien XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Dialogi: pływające, wycentrowane
hl.window_rule({
    name  = "dialogs",
    match = { class = "^(pavucontrol|nm-connection-editor|blueman-manager|org.pulseaudio.pavucontrol|xdg-desktop-portal-gtk)$" },
    float  = true,
    center = true,
    size   = "900 620",
})

-- Przezroczystość terminala (blur pod spodem)
hl.window_rule({
    name  = "kitty-opacity",
    match = { class = "^(kitty)$" },
    opacity = "0.65 0.6",
})

-- Autostart aplikacji na konkretnych workspace'ach
hl.window_rule({
    name  = "vesktop-workspace",
    match = { class = "^(vesktop)$" },
    workspace = "6 silent",
})

hl.window_rule({
    name  = "spotify-workspace",
    match = { class = "^(spotify|com\\.spotify\\.Client)$" },
    workspace = "2 silent",
})

hl.window_rule({
    name  = "steam-workspace",
    match = { class = "^(steam|Steam|com\\.valvesoftware\\.Steam)$" },
    workspace = "3 silent",
})

-- OpenMouse nie ustawia klasy okna — dopasowujemy po tytule.
hl.window_rule({
    name  = "openmouse-workspace",
    match = { title = "^(OpenMouse Desktop)$" },
    workspace = "9 silent",
})

-- Okno ściągawki skrótów
hl.window_rule({
    name  = "keybinds-window",
    match = { class = "keybinds" },
    float  = true,
    center = true,
    size   = "1040 780",
})

-- Edytor zrzutów (swappy)
hl.window_rule({
    name  = "swappy-window",
    match = { class = "^(swappy|Swappy)$" },
    float  = true,
    center = true,
    size   = "1200 800",
})

-- Odtwarzacze i małe okna
hl.window_rule({
    name  = "floating-tools",
    match = { class = "^(mpv|feh|imv|zathura)$" },
    float  = true,
    center = true,
    size   = "1200 800",
})

-- Blur dla warstw: Waybar, powiadomienia (dunst), launcher (wofi), dock
hl.layer_rule({
    name         = "waybar-blur",
    match        = { namespace = "waybar" },
    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "dunst-blur",
    match        = { namespace = "notifications" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "wofi-blur",
    match        = { namespace = "wofi" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "dock-blur",
    match        = { namespace = "nwg-dock" },
    blur         = true,
    ignore_alpha = 0.2,
})

-------------------------------
--  SKRÓTY KLAWISZOWE
-------------------------------
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileMgr))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + R",      hl.dsp.exec_cmd(menu)) -- command palette
hl.bind(mainMod .. " + L",      hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("hyprshutdown"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("~/.config/hypr/scripts/power.sh"))

-- panele i narzędzia
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/hypr/scripts/dock.sh toggle"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd("pavucontrol"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("nm-connection-editor"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a -n"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/record.sh"))
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh ocr"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("~/.config/hypr/scripts/calendar.sh"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("~/.config/hypr/scripts/notifications-center.sh"))
hl.bind(mainMod .. " + SHIFT + I", hl.dsp.exec_cmd("kitty --hold -e ~/.config/hypr/scripts/doctor.sh"))
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("kitty --class keybinds --title 'Skróty klawiszowe' -e ~/.config/hypr/scripts/keybinds.sh"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper.sh menu"))

-- okna
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + C", hl.dsp.window.center())
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pin({ action = "toggle" }))

-- fokus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- przenoszenie okien
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- zamiana miejscami
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.swap({ direction = "down" }))

-- zmiana rozmiaru z klawiatury
hl.bind(mainMod .. " + ALT + left",  hl.dsp.window.resize({ x = -40, y = 0, relative = true }))
hl.bind(mainMod .. " + ALT + right", hl.dsp.window.resize({ x = 40,  y = 0, relative = true }))
hl.bind(mainMod .. " + ALT + up",    hl.dsp.window.resize({ x = 0, y = -40, relative = true }))
hl.bind(mainMod .. " + ALT + down",  hl.dsp.window.resize({ x = 0, y = 40,  relative = true }))

-- workspace'y 1-10
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- poprzedni workspace
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))

-- scroll po workspace'ach
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- scratchpad
hl.bind(mainMod .. " + S",        hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + CTRL + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- monitory
hl.bind(mainMod .. " + comma",  hl.dsp.focus({ monitor = "DP-1" }))
hl.bind(mainMod .. " + period", hl.dsp.focus({ monitor = "DP-2" }))
hl.bind(mainMod .. " + SHIFT + comma",  hl.dsp.window.move({ monitor = "DP-1" }))
hl.bind(mainMod .. " + SHIFT + period", hl.dsp.window.move({ monitor = "DP-2" }))

-- mysz
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- multimedia (OSD przez swayosd)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --output-volume raise"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --output-volume lower"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --output-volume mute-toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --input-volume mute-toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --playerctl next"),        { locked = true })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --playerctl previous"),    { locked = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --playerctl play-pause"),  { locked = true })
hl.bind("XF86AudioPause",       hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh --playerctl play-pause"),  { locked = true })

-- schowek (cliphist + wofi)
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("~/.config/hypr/scripts/clipboard.sh"))

-- filtr nocny (hyprsunset)
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("~/.config/hypr/scripts/nightlight.sh"))

-- jasność monitorów (DDC/CI)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("~/.config/hypr/scripts/brightness.sh up 5"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("~/.config/hypr/scripts/brightness.sh down 5"), { locked = true, repeating = true })
hl.bind(mainMod .. " + SHIFT + equal", hl.dsp.exec_cmd("~/.config/hypr/scripts/brightness.sh up 5"),   { repeating = true })
hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.exec_cmd("~/.config/hypr/scripts/brightness.sh down 5"), { repeating = true })

-- zrzuty ekranu (grim + slurp [+ swappy])
hl.bind("Print",         hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh output"))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh monitor"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh region"))
hl.bind("ALT + Print",   hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh window"))
-- SUPER+SHIFT+S: hyprscreenshot (zaznaczanie/adnotacje); fallback na swappy
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hs=\"$HOME/.local/bin/hyprscreenshot\"; [ -x \"$hs\" ] || hs=\"$(command -v hyprscreenshot)\"; [ -n \"$hs\" ] && exec \"$hs\" -n -o \"$HOME/Pictures/Screenshots\"; exec ~/.config/hypr/scripts/screenshot.sh region-edit"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh window-edit"))

-- gesty (dotykowe ekrany / touchpad)
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-------------------------------
--  AUTOSTART
-------------------------------
hl.on("hyprland.start", function()
    -- pozostałość po sesji Plasma: w Hyprlandzie nie jest potrzebna,
    -- a po wylogowaniu zostaje jako failed unit
    hl.exec_cmd("systemctl --user reset-failed plasma-kactivitymanagerd.service 2>/dev/null || true")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP HYPRLAND_INSTANCE_SIGNATURE GTK_THEME QT_QPA_PLATFORMTHEME")
    -- pętla kończy się razem z Hyprlandem (hyprctl przestaje odpowiadać)
    hl.exec_cmd("while hyprctl version >/dev/null 2>&1; do waybar; sleep 1; done")
    hl.exec_cmd("~/.config/hypr/scripts/dock.sh")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh daemon")
    hl.exec_cmd("dunst")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("hyprpolkitagent 2>/dev/null || /usr/libexec/hyprpolkitagent")

    -- aplikacje użytkownika (Vesktop / Spotify / Steam; ścieżki zależne od distro)
    hl.exec_cmd("~/.config/hypr/scripts/autostart-apps.sh")

    -- historia schowka
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
