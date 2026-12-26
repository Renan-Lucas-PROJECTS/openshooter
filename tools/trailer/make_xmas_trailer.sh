#!/bin/sh
# Records and edits the Winter Warfare (1.1.0) cinematic trailer:
# snowman -> sniper shot -> the shooter -> the new 1.1.0 interface (lobby,
# modes, Play, Create server, private match, Locker, Statistics, Settings)
# -> real match gameplay with the new HUD -> OPENSHOOTER card -> RL PROJECTS.
#
#   tools/trailer/make_xmas_trailer.sh [OUTPUT.mp4]
#
# Two Godot Movie Maker passes are recorded at a fixed 30 fps in 1920x1080
# (independent of the PC's speed):
#   1. scenes/trailer/xmas_trailer.tscn: the cinematic UI tour and ending.
#   2. a real match with 8 bots on Neighborhood driven by TrailerDirector
#      segment 5 (--trailer=5), which shows the new HUD in first person.
# They are joined with fades around the gameplay section and encoded as
# H.264/AAC with normalized audio, trimmed to stay under 20 MB.
#
# Needs godot (GODOT env var, default "godot") and ffmpeg.
set -eu

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUT=${1:-"$ROOT/xmas_trailer.mp4"}
case "$OUT" in
	*.mp4) MP4="$OUT" ;;
	*) MP4="${OUT%.*}.mp4" ;;
esac
GODOT=${GODOT:-godot}
if [ -z "${WORK:-}" ]; then
	WORK=$(mktemp -d)
	CLEAN_WORK=1
else
	CLEAN_WORK=0
fi
FPS=30
# Frames 0..SPLIT_FRAME are the UI tour; the gameplay section is inserted
# right there, before the camera crane, end card and RL PROJECTS intro.
# Matches CRANE_TIME = 69.6 s in scripts/trailer/xmas_trailer.gd.
SPLIT_FRAME=2088

cleanup() {
	rm -f "$ROOT/override.cfg"
	[ "$CLEAN_WORK" = 1 ] && rm -rf "$WORK"
}
trap cleanup EXIT INT TERM

command -v ffmpeg >/dev/null 2>&1 || { echo "ffmpeg is required" >&2; exit 1; }

# Pass 1: the UI tour (keep the 1280x720 base layout, enlarge the window to
# 1080p so canvas_items stretching renders the UI crisp at 1.5x).
cat > "$ROOT/override.cfg" <<'CFG'
[display]
window/size/window_width_override=1920
window/size/window_height_override=1080
[editor]
movie_writer/mjpeg_quality=0.95
CFG

echo "== Recording the UI tour"
"$GODOT" --path "$ROOT" --write-movie "$WORK/ui.avi" --fixed-fps $FPS \
	res://scenes/trailer/xmas_trailer.tscn > "$WORK/ui.log" 2>&1 || {
		cat "$WORK/ui.log" >&2
		exit 1
	}

# Pass 2: real gameplay with the new HUD (TrailerDirector segment 5).
# Same 1280x720 base layout enlarged to 1080p as the UI tour, so the HUD
# fills the frame exactly like the game at 1920x1080 (no squeezing/clipping).
cat > "$ROOT/override.cfg" <<'CFG'
[display]
window/size/window_width_override=1920
window/size/window_height_override=1080
[editor]
movie_writer/mjpeg_quality=0.95
CFG

echo "== Recording gameplay with the new HUD"
"$GODOT" --path "$ROOT" --write-movie "$WORK/gameplay.avi" --fixed-fps $FPS -- \
	--host=normal --map=0 --bots=8 --autoplay --quality=2 --trailer=5 --name=Player \
	> "$WORK/gameplay.log" 2>&1 || true
G_START=$(sed -n 's/^TRAILER_START_FRAME=//p' "$WORK/gameplay.log" | head -1)
G_END=$(sed -n 's/^TRAILER_END_FRAME=//p' "$WORK/gameplay.log" | head -1)
if [ -z "$G_START" ] || [ -z "$G_END" ]; then
	echo "Gameplay segment did not finish; see below:" >&2
	cat "$WORK/gameplay.log" >&2
	exit 1
fi
echo "Gameplay frames: $G_START..$G_END"

SEC_A=$(awk -v f="$SPLIT_FRAME" -v fps="$FPS" 'BEGIN{printf "%.3f", f / fps}')
G_IN=$(awk -v f="$G_START" -v fps="$FPS" 'BEGIN{printf "%.3f", f / fps}')
G_OUT=$(awk -v f="$G_END" -v fps="$FPS" 'BEGIN{printf "%.3f", f / fps}')
G_DUR=$(awk -v a="$G_IN" -v b="$G_OUT" 'BEGIN{printf "%.3f", b - a}')
A_FADE=$(awk -v t="$SEC_A" 'BEGIN{printf "%.3f", t - 0.35}')
A_AUDIO_FADE=$(awk -v t="$SEC_A" 'BEGIN{printf "%.3f", t - 0.5}')
G_FADE_OUT=$(awk -v d="$G_DUR" 'BEGIN{printf "%.3f", d - 0.45}')
G_FADE_OUT_AUDIO=$(awk -v d="$G_DUR" 'BEGIN{printf "%.3f", d - 0.5}')
echo "Assembling: UI 0..${SEC_A}s + gameplay ${G_DUR}s + ending"

FILTER="[0:v]trim=start_frame=0:end_frame=$SPLIT_FRAME,setpts=PTS-STARTPTS,fps=$FPS,format=yuv420p,scale=1920:1080,fade=t=out:st=$A_FADE:d=0.35[a_v];\
 [0:a]atrim=start=0:end=$SEC_A,asetpts=PTS-STARTPTS,aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo,afade=t=out:st=$A_AUDIO_FADE:d=0.5[a_a];\
 [1:v]trim=start_frame=$G_START:end_frame=$G_END,setpts=PTS-STARTPTS,fps=$FPS,format=yuv420p,scale=1920:1080,fade=t=in:st=0:d=0.35,fade=t=out:st=$G_FADE_OUT:d=0.45[g_v];\
 [1:a]atrim=start=$G_IN:end=$G_OUT,asetpts=PTS-STARTPTS,aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo,afade=t=in:st=0:d=0.35,afade=t=out:st=$G_FADE_OUT_AUDIO:d=0.5[g_a];\
 [0:v]trim=start_frame=$SPLIT_FRAME,setpts=PTS-STARTPTS,fps=$FPS,format=yuv420p,scale=1920:1080[b_v];\
 [0:a]atrim=start=$SEC_A,asetpts=PTS-STARTPTS,aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo,afade=t=in:st=0:d=0.4[b_a];\
 [a_v][a_a][g_v][g_a][b_v][b_a]concat=n=3:v=1:a=1[vcat][acat];\
 [acat]loudnorm=I=-16:TP=-1.5:LRA=11,aresample=48000[aout]"

# Two-pass encode: ~1.4 Mbps video + 128 kbps audio keeps the 1:42 trailer
# under 20 MB while keeping the HUD and UI lettering sharp.
ffmpeg -v error -y -i "$WORK/ui.avi" -i "$WORK/gameplay.avi" -filter_complex "$FILTER" \
	-map "[vcat]" -an -c:v libx264 -preset slow -b:v 1400k -maxrate 2800k -bufsize 5600k \
	-pix_fmt yuv420p -pass 1 -passlogfile "$WORK/x264pass" -f null /dev/null
ffmpeg -v error -y -i "$WORK/ui.avi" -i "$WORK/gameplay.avi" -filter_complex "$FILTER" \
	-map "[vcat]" -map "[aout]" -c:v libx264 -preset slow -b:v 1400k -maxrate 2800k \
	-bufsize 5600k -pix_fmt yuv420p -pass 2 -passlogfile "$WORK/x264pass" \
	-movflags +faststart -c:a aac -b:a 128k "$MP4"
echo "Saved $MP4"
ls -lh "$MP4"
