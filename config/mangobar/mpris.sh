#!/bin/sh
# Prints nothing (module hides) when no player is active
case $(playerctl status 2>/dev/null) in
    Playing) icon=$(printf '\357\212\213') ;;
    Paused)  icon=$(printf '\357\205\204') ;;
    *) exit 0 ;;
esac
text=$(playerctl metadata --format '{{if artist}}{{artist}} - {{end}}{{title}}' 2>/dev/null)
printf ' %s %s\n' "$icon" "$text"
