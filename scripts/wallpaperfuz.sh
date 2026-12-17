#!/usr/bin/env bash
# wallpaper-picker — Fuzzel + swaybg
# usage: wallpaper.sh           choose with fuzzel
#        wallpaper.sh random    pick one at random

WALLPAPER_DIR="$HOME/Downloads/wallpapers/tokyonight"
LINK="$HOME/newdwl/wallpaper.png"

# Check dependencies (fuzzel is only needed for the menu)
need=(swaybg)
[[ ${1:-} != random ]] && need+=(fuzzel)
for cmd in "${need[@]}"; do
    command -v "$cmd" >/dev/null 2>&1 || {
        notify-send "Wallpaper" "Missing dependency: $cmd" 2>/dev/null
        echo "Missing dependency: $cmd" >&2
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

# Print a random wallpaper filename, avoiding the current one if possible
random() {
    local current w candidates=()
    current=$(basename -- "$(readlink -f -- "$LINK" 2>/dev/null)")
    for w in "${WALLPAPERS[@]}"; do
        [[ $w != "$current" ]] && candidates+=("$w")
    done
    ((${#candidates[@]})) || candidates=("${WALLPAPERS[@]}")
    printf '%s\n' "${candidates[RANDOM % ${#candidates[@]}]}"
}

if [[ ${1:-} == random ]]; then
    CHOICE=$(random)
else
    CHOICE=$(printf '%s\n' "${WALLPAPERS[@]}" |
        fuzzel --dmenu --prompt=" Choose Wallpaper: ")
fi

# Cancelled
[[ -z "$CHOICE" ]] && exit 0

IMAGE="$WALLPAPER_DIR/$CHOICE"

[[ -f "$IMAGE" ]] || exit 1

# Update symlink
ln -sfn -- "$IMAGE" "$LINK"

# Apply wallpaper (setsid -f keeps swaybg alive when the launcher exits)
pkill -x swaybg 2>/dev/null || true
setsid -f swaybg -i "$IMAGE" -m fill </dev/null >/dev/null 2>&1

echo "Wallpaper changed: $CHOICE"
