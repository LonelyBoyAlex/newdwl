#!/usr/bin/env bash
# wallpaper-picker — fzf + chafa sixel, pre-warmed parallel cache + swaybg
set -euo pipefail

# ── Config ──────────────────────────────────────────────────────────────────
WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Downloads/wallpapers/tokyonight}"
LINK="${WALLPAPER_LINK:-$HOME/newdwl/wallpaper.png}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/wallpreviews"
FOOT_SIZE="${FOOT_SIZE:-110x30}"   # initial foot grid (cols x rows) when launched from dwl

SCRIPT_PATH=$(readlink -f "$0" 2>/dev/null || realpath "$0" 2>/dev/null || echo "$0")

# ── Cache helpers ───────────────────────────────────────────────────────────
# Preview size comes from PV_COLS/PV_LINES (set once at startup and exported),
# so the background warmer and fzf's preview always agree on the cache key.
cache_path() {
    local key
    key=$(printf '%s:%s:%sx%s' "$1" "$(stat -c '%Y:%s' -- "$1")" \
          "${PV_COLS:-50}" "${PV_LINES:-22}" | sha256sum | cut -d' ' -f1)
    printf '%s/%s.six' "$CACHE" "$key"
}

ensure_preview() {
    PREVIEW=$(cache_path "$1")
    [[ -s $PREVIEW ]] && return 0
    mkdir -p "$CACHE"
    local temp="$PREVIEW.tmp.$$"
    if chafa -f sixel --animate off -s "${PV_COLS:-50}x${PV_LINES:-22}" -- "$1" \
            >"$temp" 2>/dev/null && [[ -s $temp ]]; then
        mv -f -- "$temp" "$PREVIEW"
    else
        rm -f -- "$temp"
        return 1
    fi
}

start_warm() {
    setsid -f flock -n "$CACHE/.warm.lock" "$SCRIPT_PATH" --warm \
        </dev/null >/dev/null 2>&1 || true
}

# ── Internal modes ──────────────────────────────────────────────────────────
case "${1:-}" in
    --preview)    # called by fzf
        [[ -f "${2:-}" ]] || exit 1
        ensure_preview "$2" || { echo "[preview failed]"; exit 1; }
        cat -- "$PREVIEW"
        exit 0 ;;
    --cache-one)  # called by the warmer, one image per process
        [[ -f "${2:-}" ]] && ensure_preview "$2" || true
        exit 0 ;;
    --warm)       # fill the whole cache in parallel, low priority
        find "$WALLPAPER_DIR" -maxdepth 1 -type f \
            \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
               -o -iname '*.webp' -o -iname '*.avif' \) -print0 |
            xargs -0 -r -n1 -P "$(nproc)" nice -n 10 "$SCRIPT_PATH" --cache-one
        exit 0 ;;
    --rewarm)     # Ctrl-R: wipe and rebuild
        rm -f -- "$CACHE"/*.six
        start_warm
        exit 0 ;;
esac

# ── Launch in foot when started from dwl ────────────────────────────────────
if [[ ! -t 0 || ! -t 1 ]]; then
    exec foot -a wallpicker -W "$FOOT_SIZE" -e "$SCRIPT_PATH"
fi

# ── Dependencies ────────────────────────────────────────────────────────────
for cmd in fzf chafa swaybg sha256sum stat flock xargs; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing dependency: $cmd" >&2; exit 1; }
done

mkdir -p "$CACHE" "$(dirname "$LINK")"

# ── Preview size (estimated from terminal; 55% pane minus borders) ──────────
tcols=$(tput cols); trows=$(tput lines)
PV_COLS=$(( tcols * 55 / 100 - 4 )); (( PV_COLS < 20 )) && PV_COLS=20
PV_LINES=$(( trows - 6 ));           (( PV_LINES < 8 ))  && PV_LINES=8
export PV_COLS PV_LINES

# ── Warm the cache in the background (instant if already cached) ────────────
start_warm

# ── Collect wallpapers (basename<TAB>fullpath) ──────────────────────────────
mapfile -t WALLPAPERS < <(
    find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
           -o -iname '*.webp' -o -iname '*.avif' \) \
        -printf '%f\t%p\n' | sort
)

((${#WALLPAPERS[@]})) || { echo "No wallpapers found in $WALLPAPER_DIR" >&2; exit 1; }

# ── FZF ─────────────────────────────────────────────────────────────────────
q_script=$(printf '%q' "$SCRIPT_PATH")

LINE=$(
    printf '%s\n' "${WALLPAPERS[@]}" |
    fzf \
        --delimiter=$'\t' \
        --with-nth=1 \
        --prompt="Wallpaper > " \
        --layout=reverse \
        --border \
        --header="Enter: Apply | Esc: Cancel | Ctrl-R: rebuild cache | ${#WALLPAPERS[@]} wallpapers" \
        --preview-window='right,55%,border-left' \
        --preview="$q_script --preview {2}" \
        --bind="ctrl-r:execute-silent($q_script --rewarm)+refresh-preview"
) || exit 0

SELECTED="${LINE#*$'\t'}"
[[ -f "$SELECTED" ]] || exit 1

# ── Apply ───────────────────────────────────────────────────────────────────
ln -sfn -- "$SELECTED" "$LINK"

old=$(pgrep -x swaybg || true)
setsid -f swaybg -i "$SELECTED" -m fill </dev/null >/dev/null 2>&1
sleep 0.2
if [[ -n "$old" ]]; then kill $old 2>/dev/null || true; fi

echo "Applied: $(basename "$SELECTED")"
