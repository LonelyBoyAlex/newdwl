#!/usr/bin/env bash
. "$HOME/.cache/hellwal/colors.sh"

DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/screenshot_$(date +'%Y-%m-%d_%H-%M-%S').png"

OPTIONS="  Area (Save & Copy)
󰋫  Area (Clipboard Only)
󰆟  Fullscreen (Save & Copy)
 Fullscreen (Clipboard Only)
󰆟  Fullscreen - 3s Delay (Save & Copy)"

CHOICE=$(printf "%s\n" "$OPTIONS" | fuzzel --dmenu --prompt="Screenshot: " --lines=5 --config=$HOME/.config/river/river-fuzzel.ini --width=40)
[ -z "$CHOICE" ] && exit 0

# Let fuzzel close completely before capturing
sleep 0.2

notify() {
    command -v notify-send >/dev/null && notify-send -i "$1" "Screenshot" "$2"
}

case "$CHOICE" in
    "  Area (Save & Copy)")
        GEOM=$(slurp) || exit 1
        grim -g "$GEOM" "$FILE"
        wl-copy < "$FILE"
        notify "$FILE" "Area saved & copied"
        ;;
    "󰋫  Area (Clipboard Only)")
        GEOM=$(slurp) || exit 1
        grim -g "$GEOM" - | wl-copy
        notify "camera-photo" "Area copied to clipboard"
        ;;
    "󰆟  Fullscreen (Save & Copy)")
        grim "$FILE"
        wl-copy < "$FILE"
        notify "$FILE" "Fullscreen saved & copied"
        ;;
    " Fullscreen (Clipboard Only)")
        grim - | wl-copy
        notify "camera-photo" "Fullscreen copied to clipboard"
        ;;
    "󰆟  Fullscreen - 3s Delay (Save & Copy)")
        sleep 3
        grim "$FILE"
        wl-copy < "$FILE"
        notify "$FILE" "Delayed fullscreen saved & copied"
        ;;
esac
