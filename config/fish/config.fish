# ============================================================
#  fish — powitanie + prompt jak z referencji
# ============================================================

# Lokalnie budowane narzędzia (hyprscreenshot, dock na Fedorze itd.)
fish_add_path --prepend "$HOME/.local/bin"

if status is-interactive
    # nie używaj domyślnego powitania fish
    set -g fish_greeting ""

    # kolor promptu
    set -g fish_color_normal dad9d7
    set -g fish_color_command dad9d7
    set -g fish_color_param 8fbf6f
    set -g fish_color_error d9705f
    set -g fish_color_comment 8f8b86
    set -g fish_color_quote d6b36a
    set -g fish_color_operator b05fa0
    set -g fish_color_autosuggestion 5c5854
end
