#!/bin/sh
# Records the Winter Warfare (1.1.0) cinematic trailer:
# snowman → sniper shot → the shooter → the new interface → RL PROJECTS.
#
#   tools/trailer/make_xmas_trailer.sh [OUTPUT.avi]
#
# Godot's Movie Maker renders scenes/trailer/xmas_trailer.tscn at a fixed
# 30 fps in 1920x1080 (MJPEG + PCM .avi), independent of the PC's speed.
# With ffmpeg on the PATH an H.264/AAC .mp4 is written next to it.
# GODOT defaults to "godot" (e.g. GODOT="flatpak run org.godotengine.Godot").
set -eu

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUT=${1:-"$ROOT/xmas_trailer.avi"}
GODOT=${GODOT:-godot}

cleanup() { rm -f "$ROOT/override.cfg"; }
trap cleanup EXIT INT TERM
# Keep the 1280x720 base layout (the menus are designed for it) and only
# enlarge the window: canvas_items stretching renders the UI crisp at 1.5x.
cat > "$ROOT/override.cfg" <<'CFG'
[display]
window/size/window_width_override=1920
window/size/window_height_override=1080
[editor]
movie_writer/mjpeg_quality=0.95
CFG

$GODOT --path "$ROOT" --write-movie "$OUT" --fixed-fps 30 res://scenes/trailer/xmas_trailer.tscn
echo "Saved $OUT"
if command -v ffmpeg >/dev/null 2>&1; then
	MP4="${OUT%.*}.mp4"
	ffmpeg -v error -y -i "$OUT" -vf "format=yuv420p" -c:v libx264 -preset slow -crf 16 -c:a aac -b:a 192k "$MP4"
	echo "Saved $MP4"
fi
