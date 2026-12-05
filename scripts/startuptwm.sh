#!/usr/bin/bash
export XDG_CURRENT_DESKTOP=dwl
export XDG_SESSION_TYPE=wayland

exec dwl -s "$HOME/newdwl/scripts/bar.sh"
