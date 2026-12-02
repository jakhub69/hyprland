function fish_right_prompt
    set -l c_dim 5c5854
    set -l c_time 8f8b86

    set_color $c_dim
    printf '%s@%s' $USER (hostname -s)
    set_color $c_time
    printf ' · %s' (date '+%H:%M')
    set_color normal
end