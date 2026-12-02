function fish_prompt
    set -l last_status $status

    # paleta (spójna z resztą dotfiles)
    set -l c_frame b3554a
    set -l c_dir   d6b36a
    set -l c_git   8fbf6f
    set -l c_dirty d9705f
    set -l c_ok    8fbf6f
    set -l c_err   d9705f

    # pełna ścieżka, z ~ zamiast $HOME
    set -l dir (string replace -- "$HOME" '~' $PWD)
    if test "$PWD" = "$HOME"
        set dir '~'
    end

    set -l path_color $c_dir
    if test "$USER" = root
        set path_color $c_err
    end

    # gałąź git + znacznik niezacommitowanych zmian
    set -l git_seg ''
    if command -q git
        set -l branch (command git symbolic-ref --short HEAD 2>/dev/null)
        if test -z "$branch"
            set branch (command git rev-parse --short HEAD 2>/dev/null)
        end
        if test -n "$branch"
            set -l dirty ''
            if test (count (command git status --porcelain --ignore-submodules 2>/dev/null)) -gt 0
                set dirty '*'
            end
            set git_seg (string join '' ' ' (set_color $c_git) $branch (set_color $c_dirty) $dirty (set_color normal))
        end
    end

    # linia 1: ╭─ ~/hyprland  main*
    set_color $c_frame
    printf '╭─'
    set_color normal
    printf ' '
    set_color -o $path_color
    printf '%s' $dir
    set_color normal
    printf '%s\n' $git_seg

    # linia 2: ╰─❯
    set_color $c_frame
    printf '╰─'
    if test $last_status -eq 0
        set_color -o $c_ok
    else
        set_color -o $c_err
    end
    printf '❯'
    set_color normal
    printf ' '
end