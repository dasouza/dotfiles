#!/bin/sh
# Current song for hyprlock.conf. Usage: lock-media.sh title|artist|cover
# title/artist print pango-safe text; cover prints the path of a local copy of the album art.
# Prints nothing when Spotify isn't running.
meta() { playerctl -p spotify metadata --format "$1" 2>/dev/null; }

case "$1" in
title | artist)
    text=$(meta "{{ $1 }}") || exit 0
    [ "${#text}" -le 60 ] || text="$(printf '%.59s' "$text")…"
    printf '%s\n' "$text" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
    ;;
cover)
    url=$(meta '{{ mpris:artUrl }}') || exit 0
    case "$url" in
    file://*) printf '%s\n' "${url#file://}" ;;
    https://*)
        dir="${XDG_RUNTIME_DIR:-/tmp}/hypr"
        file="$dir/cover-$(basename "$url" | tr -cd 'A-Za-z0-9').jpg"
        if [ ! -s "$file" ]; then
            mkdir -p "$dir"
            rm -f "$dir"/cover-*
            curl -sfL --max-time 5 -o "$file.part" "$url" && mv "$file.part" "$file" || exit 0
        fi
        printf '%s\n' "$file"
        ;;
    esac
    ;;
esac
