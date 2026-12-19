#!/bin/sh

# ── Environment ──────────────────────────────────────
export XDG_CURRENT_DESKTOP=dwl
export XDG_SESSION_TYPE=wayland

dbus-update-activation-environment --systemd \
    WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE 2>/dev/null

systemctl --user import-environment \
    WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE 2>/dev/null

systemctl --user start dwl-session.target

# ── Polkit ───────────────────────────────────────────
for p in \
    /usr/libexec/polkit-gnome-authentication-agent-1 \
    /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1
do
    if [ -x "$p" ]; then
        "$p" <&- &
        break
    fi
done

# ── Background services ─────────────────────────────
swaybg -i "$HOME/newdwl/wallpaper.png" <&- &
mako <&- &

# ── Audio ────────────────────────────────────────────
if command -v pactl >/dev/null 2>&1; then
    if ! pactl list short modules 2>/dev/null |
        grep -q 'module-switch-on-connect'; then
        pactl load-module module-switch-on-connect >/dev/null 2>&1
    fi
fi

# ── Status functions ──────────────────────────────────
network() {
    state=$(nmcli -t -f STATE general 2>/dev/null)

    case "$state" in
        connected*) printf 'NET:connected' ;;
        *)          printf 'NET:offline' ;;
    esac
}

volume() {
    vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)

    case "$vol" in
        *MUTED*)  printf 'MUTE' ;;
        Volume:*) printf '%s\n' "$vol" | awk '{printf "%.0f%%", $2 * 100}' ;;
        *)        printf 'N/A' ;;
    esac
}

brightness() {
#    brt=$(brightnessctl -m 2>/dev/null | cut -d, -f5)
    brt=$(brightnessctl -m 2>/dev/null | cut -d, -f4)
    printf '%s' "${brt:-N/A}"
}

status() {
    printf ' %s | VOL:%s | BRT:%s | %s ' \
        "$(network)" \
        "$(volume)" \
        "$(brightness)" \
        "$(date '+%a %d %b <b>%H:%M</b>')"
}

# ── Status updater ───────────────────────────────────
(
    sleep 1

    while :; do
        somebar -c status "$(status)"
        sleep 2
    done
) <&- &

# ── Launch somebar ───────────────────────────────────
exec somebar

