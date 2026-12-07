
#!/usr/bin/env bash
# wallpaper-picker — Fuzzel + swaybg

WALLPAPER_DIR="$HOME/dwllpapers"
LINK="$HOME/newdwl/wallpaper.png"

# Check dependencies
for cmd in fuzzel swaybg; do
    command -v "$cmd" >/dev/null 2>&1 || {
        notify-send "Wallpaper" "Missing dependency: $cmd" 2>/dev/null
        exit 1
    }
done

# Collect wallpapers (non-recursive)
mapfile -t WALLPAPERS < <(
    find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
           -o -iname '*.webp' -o -iname '*.avif' \) \
        -printf '%f\n' | sort
)

((${#WALLPAPERS[@]})) || {
    echo "No wallpapers found in $WALLPAPER_DIR"
    exit 1
}

# Fuzzel picker
CHOICE=$(printf '%s\n' "${WALLPAPERS[@]}" |
    fuzzel --dmenu --prompt=" Choose Wallpaper: ")

# Cancelled
[[ -z "$CHOICE" ]] && exit 0

IMAGE="$WALLPAPER_DIR/$CHOICE"

[[ -f "$IMAGE" ]] || exit 1

# Update symlink
ln -sfn -- "$IMAGE" "$LINK"

# Apply wallpaper
pkill -x swaybg 2>/dev/null || true
swaybg -i "$IMAGE" -m fill >/dev/null 2>&1 &

echo "Wallpaper changed: $CHOICE"

