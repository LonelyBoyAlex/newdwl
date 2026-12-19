#!/usr/bin/env bash
# wallpaper-picker — FZF + Sixel cache + swaybg

#WALLPAPER_DIR="$HOME/dwllpapers"
WALLPAPER_DIR="$HOME/Downloads/wallpapers/tokyonight"
LINK="$HOME/newdwl/wallpaper.png"
CACHE="$HOME/.cache/wallpreviews"

# Open Foot when launched directly from dwl
if [[ ! -t 0 || ! -t 1 ]]; then
    #exec foot -e "$0" --inside
    exec foot -a wallpicker --window-size-pixels=1280x720 \
      -e "$0" --inside
fi

# Dependencies
for cmd in fzf img2sixel swaybg sha256sum stat; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing dependency: $cmd"
        exit 1
    fi
done

mkdir -p "$CACHE"

# Return cached preview path; generate if missing
get_preview() {
    local image="$1"
    local key preview temp

    key=$(printf '%s:%s' "$image" "$(stat -c %Y -- "$image")" |
        sha256sum | cut -d' ' -f1)

    preview="$CACHE/$key.six"

    if [[ ! -s "$preview" ]]; then
        temp="$preview.tmp.$$"

        if img2sixel -w 640 -h 360 -r bilinear -q auto \
            -p 256 -E fast -o "$temp" -- "$image" 2>/dev/null; then
            mv -f -- "$temp" "$preview"
        else
            rm -f -- "$temp"
            return 1
        fi
    fi

    printf '%s\n' "$preview"
}

# FZF preview: use cache, generate on first encounter
preview_wallpaper() {
    local preview
    preview=$(get_preview "$1") || return
    cat -- "$preview"
}

# Collect wallpapers
mapfile -t WALLPAPERS < <(
    find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
           -o -iname '*.webp' -o -iname '*.avif' \) |
        sort
)

((${#WALLPAPERS[@]})) || {
    echo "No wallpapers found!"
    exit 1
}

# FZF picker with cached Sixel previews
SELECTED=$(
    printf '%s\n' "${WALLPAPERS[@]}" |
    fzf \
        --prompt="Wallpaper > " \
        --layout=reverse \
        --border \
        --header="Enter: Apply | Esc: Cancel" \
        --preview-window='right,60%,border-left' \
        --preview='bash -c '\''preview() {
            image="$1"
            key=$(printf "%s:%s" "$image" "$(stat -c %Y -- "$image")" | sha256sum | cut -d" " -f1)
            cache="$HOME/.cache/wallpreviews/$key.six"

            if [[ ! -s "$cache" ]]; then
                temp="$cache.tmp.$$"
                if img2sixel -w 1000 -h 550 -r bilinear -q auto -p 256 -E fast -o "$temp" -- "$image" 2>/dev/null; then
                    mv -f -- "$temp" "$cache"
                else
                    rm -f -- "$temp"
                    return 1
                fi
            fi

            cat -- "$cache"
        }
        preview "$1"'\'' _ {}'
)
#
        #--height=65% \
#
# Cancelled
[[ -z "$SELECTED" ]] && exit 0
[[ -f "$SELECTED" ]] || exit 1

# Update wallpaper symlink
ln -sfn -- "$SELECTED" "$LINK"

### Apply wallpaper
###pkill -x swaybg 2>/dev/null || true
###swaybg -i "$SELECTED" -m fill </dev/null >/dev/null 2>&1 &

# Apply wallpaper (setsid -f detaches it from this terminal's session)
pkill -x swaybg 2>/dev/null || true
setsid -f swaybg -i "$SELECTED" -m fill </dev/null >/dev/null 2>&1

echo "Applied: $(basename "$SELECTED")"

