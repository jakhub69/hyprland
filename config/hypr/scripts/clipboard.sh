#!/usr/bin/env bash
# ============================================================
#  Historia schowka (cliphist) w wofi — z podglądem obrazów.
#
#  Wpisy tekstowe pokazują początek tekstu, obrazy dostają
#  miniaturkę (wofi --allow-images). Wybór kopiuje wpis z powrotem
#  do schowka. Miniatury są cache'owane w ~/.cache/hypr/clipboard.
#
#  Limit wpisów: CLIPBOARD_LIMIT (domyślnie 80).
# ============================================================
set -uo pipefail

clip_dir="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/clipboard"
thumb_dir="$clip_dir/thumbs"
list_file="$clip_dir/list"
map_file="$clip_dir/map"
limit="${CLIPBOARD_LIMIT:-80}"

mkdir -p "$thumb_dir"
find "$thumb_dir" -type f -mtime +7 -delete 2>/dev/null || true

mapfile -t entries < <(cliphist list 2>/dev/null | head -n "$limit")
if (( ${#entries[@]} == 0 )); then
    notify-send -a "Schowek" "Historia schowka jest pusta" >/dev/null 2>&1 || true
    exit 0
fi

: > "$list_file"
: > "$map_file"

i=0
for entry in "${entries[@]}"; do
    id="${entry%%$'\t'*}"
    preview="${entry#*$'\t'}"
    display=""
    imgtype=""

    if [[ "$preview" == \[\[[[:space:]]binary* ]]; then
        imgtype="$(printf '%s' "$preview" | grep -oE '(png|jpe?g|webp|bmp|gif)' | head -1 || true)"
        thumb="$thumb_dir/$id.png"

        if [[ ! -s "$thumb" ]]; then
            tmp="$(mktemp --suffix=.png)"
            if printf '%s' "$entry" | cliphist decode >"$tmp" 2>/dev/null && [[ -s "$tmp" ]]; then
                if command -v magick >/dev/null 2>&1; then
                    magick "$tmp" -thumbnail 220x220 "$thumb" 2>/dev/null || cp -f "$tmp" "$thumb"
                elif command -v convert >/dev/null 2>&1; then
                    convert "$tmp" -thumbnail 220x220 "$thumb" 2>/dev/null || cp -f "$tmp" "$thumb"
                elif command -v ffmpeg >/dev/null 2>&1; then
                    ffmpeg -loglevel error -y -i "$tmp" \
                        -vf 'scale=220:220:force_original_aspect_ratio=decrease' \
                        "$thumb" 2>/dev/null || cp -f "$tmp" "$thumb"
                else
                    cp -f "$tmp" "$thumb"
                fi
            fi
            rm -f "$tmp"
        fi

        if [[ -s "$thumb" ]]; then
            display="img:$thumb:text:🖼  ${preview}"
        else
            display="🖼  ${preview}"
        fi
    else
        text="$(printf '%s' "$preview" | tr '\n\t' '  ' | cut -c1-220)"
        display="$text"
    fi

    # Duplikaty tekstu dostają numer, żeby wybór był jednoznaczny.
    if grep -Fxq -- "$display" "$list_file" 2>/dev/null; then
        display="$display  [$((i + 1))]"
    fi

    printf '%s\n' "$display" >>"$list_file"
    printf '%s\n' "$(printf '%s' "$entry" | base64 -w0)" >>"$map_file"
    ((i++))
done

choice="$(wofi --dmenu --prompt "clipboard" --width 760 --height 460 \
    --cache-file /dev/null --insensitive --allow-images --parse-search \
    --define image_size=64 <"$list_file")" || exit 0

[[ -n "${choice:-}" ]] || exit 0

line="$(grep -Fnx -- "$choice" "$list_file" 2>/dev/null | head -1 | cut -d: -f1)"
if [[ -z "$line" && "$choice" == img:* ]]; then
    # Gdyby wofi zwrócił tylko część tekstową wpisu obrazu.
    stripped="${choice#img:*:text:}"
    line="$(grep -Fnx -- "$stripped" "$list_file" 2>/dev/null | head -1 | cut -d: -f1)"
fi
[[ -n "$line" ]] || exit 0

entry_b64="$(sed -n "${line}p" "$map_file")"
[[ -n "$entry_b64" ]] || exit 0
entry="$(printf '%s' "$entry_b64" | base64 -d)"

if [[ "$entry" == *$'\t'\[\[[[:space:]]binary* ]]; then
    imgtype="$(printf '%s' "${entry#*$'\t'}" | grep -oE '(png|jpe?g|webp|bmp|gif)' | head -1 || true)"
    [[ "$imgtype" == "jpg" ]] && imgtype="jpeg"
    if [[ -n "$imgtype" ]]; then
        printf '%s' "$entry" | cliphist decode | wl-copy --type "image/$imgtype"
    else
        printf '%s' "$entry" | cliphist decode | wl-copy
    fi
    notify-send -a "Schowek" "Skopiowano obraz do schowka" "wpis #$line" >/dev/null 2>&1 || true
else
    printf '%s' "$entry" | cliphist decode | wl-copy
    notify-send -a "Schowek" "Skopiowano do schowka" "wpis #$line" >/dev/null 2>&1 || true
fi
