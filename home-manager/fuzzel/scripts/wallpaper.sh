#!/usr/bin/env bash
set -euo pipefail

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpaper}"
CACHE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper_current"
THUMB_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-thumbs"
FUZZEL_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/fuzzel/fuzzel.ini"

# Picker look (fuzzel). Raise ROW_HEIGHT for bigger thumbnails in the list.
THUMB_SIZE="${THUMB_SIZE:-512}"       # width of the generated PNG thumbnails, in px
ROW_HEIGHT="${ROW_HEIGHT:-96}"        # height of one row = size of its thumbnail
VISIBLE_ROWS="${VISIBLE_ROWS:-6}"     # rows shown at once
PICKER_WIDTH="${PICKER_WIDTH:-50}"    # window width, in characters
PREVIEW_RATIO="${PREVIEW_RATIO:-0.7}" # big preview vs window size once few matches are left

apply_wallpaper() {
	local img="$1"
	[ -f "$img" ] || return 1
	command -v wbg >/dev/null 2>&1 || return 1

	pkill -x wbg 2>/dev/null || true
	nohup wbg "$img" >/dev/null 2>&1 &
	disown

	mkdir -p "$(dirname "$CACHE_FILE")"
	printf '%s\n' "$img" >"$CACHE_FILE"
}

# `wallpaper.sh --restore` re-applies the last wallpaper (run it from the sway config).
if [ "${1:-}" = "--restore" ]; then
	[ -f "$CACHE_FILE" ] || exit 0
	apply_wallpaper "$(head -n1 "$CACHE_FILE")" || true
	exit 0
fi

fail() {
	notify-send -u critical "Wallpaper" "$1" 2>/dev/null || true
	exit 1
}

command -v ffmpeg >/dev/null 2>&1 || fail "ffmpeg is needed to build thumbnails"
[ -d "$WALLPAPER_DIR" ] || fail "Folder not found: $WALLPAPER_DIR"

# fuzzel only draws icons from PNG/SVG, so every image gets a PNG thumbnail that is
# built once and cached (keyed by path + mtime).
make_thumb() {
	local img="$1" key thumb
	key=$(printf '%s:%s' "$img" "$(stat -c %Y "$img")" | sha1sum | cut -c1-16)
	thumb="$THUMB_DIR/$key.png"
	if [ ! -s "$thumb" ]; then
		ffmpeg -nostdin -loglevel error -y -i "$img" -frames:v 1 \
			-vf "scale=${THUMB_SIZE}:-2" "$thumb" || {
			rm -f "$thumb"
			return 1
		}
	fi
	printf '%s' "$thumb"
}

mkdir -p "$THUMB_DIR"
list=$(mktemp)
cfg=$(mktemp --suffix=.ini)
trap 'rm -f "$list" "$cfg"' EXIT

# One line per image in rofi's extended dmenu format: label NUL "icon" US icon-path.
# fuzzel prints the index of the chosen line, which maps back to $images.
images=()
while IFS= read -r -d '' img; do
	thumb=$(make_thumb "$img") || continue
	images+=("$img")
	printf '%s\0icon\x1f%s\n' "${img#"$WALLPAPER_DIR"/}" "$thumb" >>"$list"
done < <(find "$WALLPAPER_DIR" -maxdepth 2 -type f \
	\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) -print0 | sort -z)

[ "${#images[@]}" -gt 0 ] || fail "No images found in $WALLPAPER_DIR"

# Reuse the normal fuzzel theme, only change the size of the window and the images.
{
	[ -f "$FUZZEL_CONF" ] && printf 'include=%s\n' "$FUZZEL_CONF"
	printf '[main]\nlines=%s\nwidth=%s\nline-height=%s\nimage-size-ratio=%s\nicons-enabled=yes\n' \
		"$VISIBLE_ROWS" "$PICKER_WIDTH" "$ROW_HEIGHT" "$PREVIEW_RATIO"
} >"$cfg"

idx=$(fuzzel --dmenu --index --config="$cfg" --prompt=" Wallpaper: " <"$list") || exit 0
[[ "$idx" =~ ^[0-9]+$ ]] || exit 0
wallpaper_selected="${images[$idx]}"

if apply_wallpaper "$wallpaper_selected"; then
	notify-send -t 2000 "Wallpaper" "${wallpaper_selected#"$WALLPAPER_DIR"/}" 2>/dev/null || true
else
	notify-send -u critical "Wallpaper" "Failed to apply: $wallpaper_selected" 2>/dev/null || true
	exit 1
fi
