#!/usr/bin/env bash

pgrep -x rofi >/dev/null && exit 0

dir="$HOME"
clip=""
mode=""
hidden=1

notify() {
    dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Files" "$1" "$2"
}

menu() {
    rofi -dmenu -i -p "$1" -kb-custom-1 "Alt+Return" \
        -theme-str "configuration { location: 0; show-icons: false; } window { width: 680px; padding: 12px; } mainbox { children: [ inputbar, listview ]; } listview { lines: $2; spacing: 4px; } element { padding: 8px 12px; }"
}

input() {
    local ph="${2//\"/\\\"}"
    rofi -dmenu -p "$1" \
        -theme-str "configuration { location: 0; } window { width: 420px; padding: 12px; } mainbox { children: [ inputbar ]; } entry { placeholder: \"$ph\"; }"
}

preview() {
    local t="$1" name out=""
    name=$(basename "$t")
    if [ -d "$t" ]; then
        out=$(ls -lhA --group-directories-first "$t" 2>/dev/null | head -n 45)
    elif [[ "${name,,}" =~ \.(zip|tar.*|7z|rar|zst)$ ]]; then
        out=$(bsdtar -tf "$t" 2>/dev/null | head -n 45)
    elif file --mime-type -Lb "$t" | grep -qE "^(text/|application/(json|javascript|xml))"; then
        out=$(head -n 60 "$t")
    else
        out=$(file -Lb "$t")
    fi
    printf "%s\n" "${out:-(Empty)}" | rofi -dmenu -no-custom \
        -theme-str 'configuration { location: 0; } window { width: 760px; padding: 12px; } mainbox { children: [ listview ]; } listview { lines: 20; spacing: 2px; } element { padding: 4px 10px; } element-text { font: "JetBrainsMono Nerd Font 10.5"; }' >/dev/null
}

get_icon() {
    [ -d "$1" ] && echo "" && return
    case "${1,,}" in
        *.sh|*.py|*.fish) echo "" ;;
        *.conf|*.ini|*.rasi|*.json|*.toml|*.yaml|*.yml) echo "" ;;
        *.png|*.jpg|*.jpeg|*.webp|*.gif) echo "" ;;
        *.mp4|*.mkv|*.webm|*.avi) echo "" ;;
        *.mp3|*.flac|*.ogg|*.wav) echo "" ;;
        *.zip|*.tar*|*.7z|*.rar|*.zst) echo "" ;;
        *.pdf|*.md|*.txt) echo "" ;;
        *) echo "" ;;
    esac
}

actions_menu() {
    local t="$1" name list act
    name=$(basename "$t")
    list=$'  Open\n  Quick Preview\n  Open Terminal Here\n  Copy\n  Cut\n  Duplicate\n  Rename\n  Compress (.zip)\n  Info (Size & Perms)\n  Copy Path'

    if [ -f "$t" ]; then
        list+=$'\n  Make Executable (+x)\n  Upload & Copy Link\n  Copy SHA256'
        [[ "${name,,}" =~ \.(sh|py)$ ]] && list+=$'\n  Run in Terminal'
        [[ "${name,,}" =~ \.(png|jpg|jpeg|webp|gif)$ ]] && list+=$'\n  Set as Wallpaper'
    fi
    list+=$'\n  Delete'

    act=$(printf "%s\n" "$list" | menu "  $name" 12)
    [ -z "$act" ] && return

    case "$act" in
        *"Quick Preview"*) preview "$t" ;;
        *"Run in Terminal"*)
            cmd="bash"
            [[ "${name,,}" == *.py ]] && cmd="python3"
            kitty -e bash -c "$cmd \"\$1\"; echo; read -rp 'Press Enter to close...'" _ "$t" >/dev/null 2>&1 &
            exit 0 ;;
        *"Open Terminal Here"*)
            target_dir="$t"
            [ ! -d "$t" ] && target_dir=$(dirname "$t")
            kitty --directory "$target_dir" >/dev/null 2>&1 &
            exit 0 ;;
        *"Open"*)
            if [ -d "$t" ]; then
                dir="$t"
                return
            fi
            bash "$HOME/.scripts/menu/openhelpermenu.sh" "$t"
            exit 0 ;;
        *"Duplicate"*)
            dup="$(dirname "$t")/${name}_copy"
            if [ -e "$dup" ]; then
                notify "Already exists" "${name}_copy"
            else
                cp -r "$t" "$dup" && notify "Duplicated" "${name}_copy"
            fi ;;
        *"Upload & Copy Link"*)
            notify "Uploading..." "$name"
            url=$(curl -s -F "file=@$t" https://0x0.st 2>/dev/null)
            if [[ "$url" == http* ]]; then
                printf "%s" "$url" | xclip -selection clipboard
                notify "Uploaded (Link copied)" "$url"
            else
                notify "Upload failed" "$name"
            fi ;;
        *"Copy Path"*)
            printf "%s" "$t" | xclip -selection clipboard
            notify "Copied path" "$t" ;;
        *"Copy SHA256"*)
            h=$(sha256sum "$t" | awk '{print $1}')
            printf "%s" "$h" | xclip -selection clipboard
            notify "Copied SHA256" "$h" ;;
        *"Copy"*)
            clip="$t"
            mode="copy"
            notify "Copied to buffer" "$name" ;;
        *"Cut"*)
            clip="$t"
            mode="cut"
            notify "Cut to buffer" "$name" ;;
        *"Rename"*)
            new=$(input "  Rename" "$name")
            if [ -n "$new" ] && [ "$new" != "$name" ]; then
                if [ -e "$(dirname "$t")/$new" ]; then
                    notify "Already exists" "$new"
                else
                    mv "$t" "$(dirname "$t")/$new" && notify "Renamed" "$name → $new"
                fi
            fi ;;
        *"Compress (.zip)"*)
            zip="$(dirname "$t")/${name}.zip"
            if [ -e "$zip" ]; then
                notify "Already exists" "${name}.zip"
            else
                (cd "$(dirname "$t")" && bsdtar -a -cf "${name}.zip" "$name") && notify "Compressed" "${name}.zip"
            fi ;;
        *"Info (Size & Perms)"*)
            notify "Info: $name" "Size: $(du -sh "$t" 2>/dev/null | awk '{print $1}') | Perms: $(stat -c "%A (%a)" "$t" 2>/dev/null)" ;;
        *"Make Executable"*)
            chmod +x "$t" && notify "Permissions updated" "+x $name" ;;
        *"Set as Wallpaper"*)
            feh --no-fehbg --bg-fill "$t" && cp "$t" "$HOME/.wallpapers/wall.jpg" && notify "Wallpaper updated" "$name" ;;
        *"Delete"*)
            ok=$(printf "  Cancel\n  Confirm Delete\n" | menu "Delete $name?" 2)
            if [[ "$ok" == *"Confirm Delete"* ]]; then
                rm -rf "$t" && notify "Deleted" "$name"
            fi ;;
    esac
}

while true; do
    list=$'  ..\n  Search Files\n  Bookmarks\n  New File / Folder\n  Toggle Hidden\n'
    [ -n "$clip" ] && { [ -e "$clip" ] || [ -L "$clip" ]; } && list+="  Paste ($(basename "$clip"))"$'\n'$'  Clear Buffer\n'

    flags="-1"
    [ "$hidden" -eq 1 ] && flags="-1A"

    while IFS= read -r item; do
        [ -z "$item" ] && continue
        list+="$(get_icon "$dir/$item")  $item"$'\n'
    done < <(ls $flags --group-directories-first "$dir" 2>/dev/null)

    chosen=$(printf "%s" "$list" | menu "  ${dir/#$HOME/\~}" 15)
    code=$?
    [ -z "$chosen" ] && exit 0
    target="${chosen#?  }"

    case "$chosen" in
        "  ..") dir=$(dirname "$dir") ;;
        "  Search Files")
            found=$(cd "$dir" && find . -maxdepth 4 -not -path '*/.*' 2>/dev/null | sed 's|^\./||' | tail -n +2 | menu "  Find in ${dir/#$HOME/\~}" 14)
            if [ -n "$found" ] && { [ -e "$dir/$found" ] || [ -L "$dir/$found" ]; }; then
                if [ -d "$dir/$found" ]; then
                    dir="$dir/$found"
                else
                    actions_menu "$dir/$found"
                fi
            fi ;;
        "  Bookmarks")
            bm=$(printf "%s\n" $'  Home (~)\n  Downloads\n  Config (~/.config)\n  Scripts (~/.scripts)\n  Dotfiles (~/dotfiles-bspwm)\n  USB / Media (/media)' | menu "  Bookmarks" 6)
            case "$bm" in
                *"Home"*) dir="$HOME" ;;
                *"Downloads"*) [ -d "$HOME/Downloads" ] && dir="$HOME/Downloads" ;;
                *"Config"*) dir="$HOME/.config" ;;
                *"Scripts"*) [ -d "$HOME/.scripts" ] && dir="$HOME/.scripts" ;;
                *"Dotfiles"*) [ -d "$HOME/dotfiles-bspwm" ] && dir="$HOME/dotfiles-bspwm" ;;
                *"USB / Media"*)
                    if [ -d "/media/$USER" ]; then
                        dir="/media/$USER"
                    elif [ -d "/media" ]; then
                        dir="/media"
                    fi ;;
            esac ;;
        "  Toggle Hidden") hidden=$((1 - hidden)) ;;
        "  New File / Folder")
            type=$(printf "  New File\n  New Folder\n" | menu "Create in ${dir/#$HOME/\~}" 2)
            if [[ "$type" == *"New File"* ]]; then
                n=$(input "  File Name" "script.sh")
                if [ -n "$n" ]; then
                    if [ -e "$dir/$n" ]; then
                        notify "Already exists" "$n"
                    else
                        touch "$dir/$n" && notify "Created file" "$n"
                    fi
                fi
            elif [[ "$type" == *"New Folder"* ]]; then
                n=$(input "  Folder Name" "new_folder")
                if [ -n "$n" ]; then
                    if [ -e "$dir/$n" ]; then
                        notify "Already exists" "$n"
                    else
                        mkdir -p "$dir/$n" && notify "Created folder" "$n"
                    fi
                fi
            fi ;;
        "  Paste ("*)
            if [ -e "$clip" ] || [ -L "$clip" ]; then
                b=$(basename "$clip")
                if [ -e "$dir/$b" ] || [ -L "$dir/$b" ]; then
                    notify "Already exists" "$b"
                elif [[ -d "$clip" && "$dir/" == "$clip/"* ]]; then
                    notify "Cannot paste into itself" "$b"
                elif [ "$mode" = "copy" ]; then
                    cp -r "$clip" "$dir/$b" && notify "Pasted" "$b"
                elif [ "$mode" = "cut" ]; then
                    if mv "$clip" "$dir/$b"; then
                        notify "Moved" "$b"
                        clip=""
                        mode=""
                    fi
                fi
            fi ;;
        "  Clear Buffer")
            clip=""
            mode=""
            notify "Buffer cleared" "" ;;
        *)
            if [ -e "$dir/$target" ] || [ -L "$dir/$target" ]; then
                if [ "$code" -eq 10 ] || [ ! -d "$dir/$target" ]; then
                    actions_menu "$dir/$target"
                else
                    dir="$dir/$target"
                fi
            fi ;;
    esac
done
