#!/bin/sh
swaybg -i "$HOME/newdwl/wallpaper.png" &

status() {
    vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
    case "$vol" in
        *MUTED*) v="MUTE" ;;
        *) v=$(echo "$vol" | awk '{printf "%.0f%%", $2*100}') ;;
    esac
    brt=$(brightnessctl -m 2>/dev/null | cut -d, -f4)
    echo "VOL:$v | BRT:$brt | $(date '+%a %d %b %H:%M')"
}

( sleep 1; while :; do
    somebar -c status "$(status)"
    sleep 2
  done ) <&- &
exec somebar
