# ============================================================
#  fish — powitanie + prompt jak z referencji
# ============================================================

# Lokalnie budowane narzędzia (hyprscreenshot, dock na Fedorze itd.)
fish_add_path --prepend "$HOME/.local/bin"

# Ciemny wariant Adwaita dla aplikacji GTK uruchamianych z terminala
set -gx GTK_THEME Adwaita:dark
set -gx QT_QPA_PLATFORMTHEME gtk3

if status is-interactive
    # nie używaj domyślnego powitania fish
    set -g fish_greeting ""

    # paleta: ciepłe kamienie + akcenty z Hyprlanda
    set -g fish_color_normal dad9d7
    set -g fish_color_command dad9d7
    set -g fish_color_keyword b05fa0
    set -g fish_color_param 8fbf6f
    set -g fish_color_error d9705f
    set -g fish_color_comment 8f8b86
    set -g fish_color_quote d6b36a
    set -g fish_color_operator b05fa0
    set -g fish_color_escape b05fa0
    set -g fish_color_redirection d6b36a
    set -g fish_color_autosuggestion 5c5854
    set -g fish_color_cwd d6b36a
    set -g fish_color_cwd_root d9705f
    set -g fish_color_user 8f8b86
    set -g fish_color_host 8f8b86
    set -g fish_color_cancel d9705f
    set -g fish_color_valid_path --underline
    set -g fish_color_selection --background=3b3736
    set -g fish_color_search_match --background=3b3736
    set -g fish_color_history_current --bold

    # menu uzupełnień
    set -g fish_pager_color_prefix 8fbf6f
    set -g fish_pager_color_completion dad9d7
    set -g fish_pager_color_description 8f8b86
    set -g fish_pager_color_selected_background --background=3b3736
end
