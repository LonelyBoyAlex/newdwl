#!/bin/sh
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=dwl
systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
systemctl --user start dwl-session.target
# polkit agent (mate-polkit: confirm the path with rpm -ql mate-polkit)
#for p in /usr/libexec/polkit-mate-authentication-agent-1 \
#         /usr/lib/mate-polkit/polkit-mate-authentication-agent-1; do
#    [ -x "$p" ] && { "$p" <&- & break; }
#done
# polkit agent (gnome-polkit: confirm the path with rpm -ql mate-polkit)
for p in /usr/libexec/polkit-gnome-authentication-agent-1 \
         /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1; do
    [ -x "$p" ] && { "$p" <&- & break; }
done

swaybg -i "$HOME/newdwl/wallpaper.png" <&- &
mako &

pactl load-module module-switch-on-connect &

network() {
    state=$(nmcli -t -f STATE general 2>/dev/null)

    case "$state" in
        connected*) echo "NET:connected" ;;
        *)          echo "NET:no network" ;;
    esac
}

status() {
    vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
    case "$vol" in
        *MUTED*) v="MUTE" ;;
        *) v=$(echo "$vol" | awk '{printf "%.0f%%", $2*100}') ;;
    esac

    brt=$(brightnessctl -m 2>/dev/null | cut -d, -f4)

    echo " $(network) | VOL:$v | BRT:$brt | $(date '+%a %d %b <b>%H:%M</b>') "
}



( sleep 1; while :; do
    somebar -c status "$(status)"
    sleep 2
  done ) <&- &
exec somebar
