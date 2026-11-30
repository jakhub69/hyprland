function fish_prompt
    set -l last_status $status

    set_color normal
    printf '%s@%s' $USER (hostname -s)

    if test $last_status -ne 0
        set_color '#d9705f'
    else
        set_color '#b3554a'
    end
    printf ' ➜ '

    set_color normal
end
