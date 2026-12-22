#!/usr/bin/env bash

file="$1"
[ -z "$file" ] || [ ! -e "$file" ] && exit 0

base=$(basename "$file")
mime=$(file --mime-type -Lb "$file")

case "${base,,}" in
    *.sh|*.py|*.fish|*.conf|*.ini|*.rasi|*.json|*.toml|*.yaml|*.yml|*.md|*.txt|*.css|*.html|*.lua|*.c|*.cpp|*.rs|*.go)
        kitty -e micro "$file" >/dev/null 2>&1 &
        exit 0
        ;;
esac

case "$mime" in
    text/*|application/json|application/javascript|application/xml|inode/x-empty)
        kitty -e micro "$file" >/dev/null 2>&1 &
        ;;
    image/*)
        feh --scale-down --auto-zoom "$file" >/dev/null 2>&1 &
        ;;
    video/*|audio/*)
        mpv "$file" >/dev/null 2>&1 &
        ;;
    application/zip|application/x-tar|application/gzip|application/x-7z-compressed|application/x-rar|application/zstd|application/x-xz|application/x-bzip2)
        name="${base%.tar.*}"
        [ "$name" = "$base" ] && name="${base%.*}"
        [ -z "$name" ] && name="extracted"
        parent=$(dirname "$file")
        dir="$parent/$name"
        i=1
        while [ -e "$dir" ]; do
            dir="$parent/${name}_$i"
            ((i++))
        done
        if mkdir -p "$dir" && bsdtar -xf "$file" -C "$dir" 2>/dev/null; then
            dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Files" "Extracted to $(basename "$dir")"
        else
            rmdir "$dir" 2>/dev/null
            dunstify -t 3000 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Files" "Failed to extract $base"
        fi
        ;;
    *)
        xdg-open "$file" >/dev/null 2>&1 &
        ;;
esac
