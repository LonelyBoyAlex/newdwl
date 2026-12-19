#!/bin/sh

# Session environment
export XDG_CURRENT_DESKTOP=dwl
export XDG_SESSION_TYPE=wayland

# Launch dwl
exec dwl -s "$HOME/newdwl/scripts/bar.sh"

