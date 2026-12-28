#!/bin/sh
# theme.sh [pick|restore|/path/to/img]   (no arg = random)
walls="$HOME/Downloads/wallpapers/dwmwalls2"
cache="$HOME/.cache/hellwal"
last="$HOME/.cache/river-wall"
thumbs="$HOME/.cache/wallimg"
rasi="$HOME/.config/river/wallpicker.rasi"

list() { find "$walls" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \); }

# rofi rows: name\0icon\x1fthumbnail
entries() {
    mkdir -p "$thumbs"
    list | sort | while IFS= read -r wp; do
        name=${wp#"$walls"/}
        thumb="$thumbs/$(printf '%s' "$name" | tr '/' '_').png"
        # (re)generate if missing or the wallpaper is newer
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
    restore) img=$(cat "$last" 2>/dev/null); [ -f "$img" ] || img=$(list | shuf -n1) ;;
    "")      img=$(list | shuf -n1) ;;
    *)       img=$1 ;;
esac
[ -f "$img" ] || { notify-send "theme.sh" "no wallpaper (put some in $walls)"; exit 1; }

(
    n=0
    until awww query >/dev/null 2>&1 || [ $n -ge 20 ]; do sleep 0.1; n=$((n+1)); done
    awww img "$img" --transition-type wave --transition-angle 90 --transition-duration 2
) &
hellwal -i "$img" || exit 1
echo "$img" > "$last"

sh "$cache/river-colors.sh"
pkill -USR2 -x waybar
makoctl reload 2>/dev/null
ln -sf ~/.cache/hellwal/colors.json ~/.cache/wal/colors.json
pywalfox update
