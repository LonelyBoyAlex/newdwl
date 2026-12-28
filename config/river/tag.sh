#!/bin/sh
# tag.sh go N | next | prev | send-next | send-prev | back
f="${XDG_RUNTIME_DIR:-/tmp}/river-tag"
read -r cur old 2>/dev/null < "$f"
cur=${cur:-1} old=${old:-1}
next=$((cur % 9 + 1))
prev=$(((cur + 7) % 9 + 1))

go() {
    [ "$1" -ne "$cur" ] && echo "$1 $cur" > "$f"
    riverctl set-focused-tags $((1 << ($1 - 1)))
}
send() { riverctl set-view-tags $((1 << ($1 - 1))); }

case $1 in
    go)        go "$2" ;;
    next)      go $next ;;
    prev)      go $prev ;;
    send-next) send $next; go $next ;;
    send-prev) send $prev; go $prev ;;
    back)      go "$old" ;;
esac
