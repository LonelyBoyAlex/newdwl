#!/bin/sh
swaybg -i "$HOME/newdwl/wallpaper.png" &
( sleep 1; while :; do
    somebar -c status "$(date '+%a %d %b %H:%M')"
    sleep 30
  done ) <&- &
exec somebar
