#!/usr/bin/env bash
# powermenu.sh — dwl + fuzzel power menu
. "$HOME/.cache/hellwal/colors.sh"
# ── Gruvbox Material Soft Dark ──────────────────────────────
FONT="JetBrains Mono Nerd Font Propo:size=16"

#BG="32302fff"
#FG="d4be98ff"
#SEL_BG="d8a657ff"
#SEL_FG="32302fff"
#BORDER="ab8ee2ff"

PROMPT="  Power >> "
LINES=4

# ── Lock command ─────────────────────────────────────────────
lock_cmd() {
    if command -v swaylock &>/dev/null; then
        swaylock -f
    else
        notify-send "Power menu" "No Wayland locker found."
    fi
}

# ── Logout command ───────────────────────────────────────────
logout_cmd() {
    mmsg dispatch quit
}

# ── Menu entries ─────────────────────────────────────────────
ENTRIES="  󰐥  Poweroff
  󰌾  Lock
  󰜉  Reboot
  󰍃  Logout"

# ── Fuzzel arguments ─────────────────────────────────────────
FUZZEL_ARGS=(
    --dmenu
    --prompt="$PROMPT"
    #--font="$FONT"
    --lines="$LINES"
    #--background="$BG"
    #--text-color="$FG"
    #--selection-color="$SEL_BG"
    #--selection-text-color="$SEL_FG"
    --config=$HOME/.config/mango/mango-fuzzel.ini
    #--border-width=2
)

# ── Show menu ────────────────────────────────────────────────
command -v fuzzel >/dev/null || exit 1

CHOICE=$(printf '%s\n' "$ENTRIES" | fuzzel "${FUZZEL_ARGS[@]}")

# ── Execute selection ────────────────────────────────────────
case "$CHOICE" in
    *Lock*)     lock_cmd ;;
    *Logout*)   logout_cmd ;;
    *Reboot*)   systemctl reboot ;;
    *Poweroff*) systemctl poweroff ;;
    *)          exit 0 ;;
esac

