#!/bin/sh
# theme.sh [pick|restore|/path/to/img]   (no arg = random)
walls="$HOME/Downloads/wallpapers/dwmwalls"
cache="$HOME/.cache/hellwal"
last="$HOME/.cache/mango-wall"
thumbs="$HOME/.cache/wallimg"
rasi="$HOME/.config/mango/wallpicker.rasi"

list() {
    [ -d "$walls" ] || return 1
    find -L "$walls" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \)
}

entries() {
    mkdir -p "$thumbs"
    list | sort | while IFS= read -r wp; do
        name=${wp#"$walls"/}
        thumb="$thumbs/$(printf '%s' "$name" | tr '/' '_').png"
        if [ ! -f "$thumb" ] || [ "$wp" -nt "$thumb" ]; then
            magick "$wp" -resize 300x300^ -gravity center -extent 300x300 "$thumb"
        fi
        printf '%s\0icon\037%s\n' "$name" "$thumb"
    done
}

case "$1" in
    pick)
        choice=$(entries | rofi -dmenu -i -show-icons -p wall -theme "$rasi")
        [ -n "$choice" ] || exit 0
        img="$walls/$choice" ;;
    restore)
        img=$(cat "$last" 2>/dev/null)
        [ -f "$img" ] || img=$(list | shuf -n 1) ;;
    ""|random)
        img=$(list | shuf -n 1) ;;
    *)
        img=$1 ;;
esac

if [ ! -f "$img" ]; then
    notify-send "theme.sh" "no wallpaper in $walls (check path/extensions)"
    exit 1
fi

(
    n=0
    until awww query >/dev/null 2>&1 || [ "$n" -ge 20 ]; do
        sleep 0.1
        n=$((n + 1))
    done
    awww img "$img" --transition-type wave --transition-angle 90 --transition-duration 2
) &

hellwal -i "$img" || exit 1
mkdir -p "$(dirname "$last")"
printf '%s\n' "$img" > "$last"

# sh "$cache/river-colors.sh"
command -v mmsg >/dev/null 2>&1 && mmsg -d reload_config 2>/dev/null
pkill -x mangobar && setsid -f mangobar >/dev/null 2>&1
makoctl reload 2>/dev/null
mkdir -p "$HOME/.cache/wal"
[ -f "$cache/colors.json" ] && ln -sf "$cache/colors.json" "$HOME/.cache/wal/colors.json"
command -v pywalfox >/dev/null 2>&1 && pywalfox update 2>/dev/null &
