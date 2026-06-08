# Fix lipsync problems with video files
#
# Some video players do not read lipsync delays of audio tracks encoded using MP4/M4V "Edit Lists" (edts/elst)
# Check with `ffmpeg -i video.m4v -f ffmetadata` if the file has such a edit list delay, e.g.
# `Stream #0:1[0x2](deu): Audio: aac (LC) (mp4a), 48000 Hz, stereo, fltp, 160 kb/s, start 1.106000 (default)`
fixlipsync() {
	local input="$1"
	local output="$2"

	if [[ -z "$input" ]]; then
		echo "Usage: fixlipsync <input.m4v> <output.m4v>" >&2
		echo >&2
		echo "Fix lipsync problems occurring when video players do not read lipsync delays of " >&2
		echo "audio tracks encoded using MP4/M4V Edit Lists (edts/elst)." >&2
		echo >&2
		echo 'Tip: for f in "S01E"{01..10}*(N); do fixlipsync "$f" "/Volumes/X/$f"; done' >&2
		return 1
	fi

	if [[ ! -f "$input" ]]; then
		echo "File not found: $input" >&2
		return 1
	fi

	if ! command -v ffmpeg >/dev/null 2>&1; then
		echo "Missing dependency: ffmpeg" >&2
		return 1
	fi

	if [[ -z "$output" ]]; then
		output="${input:r}.lipsynced.m4v"
	fi

	ffmpeg -hide_banner -y \
		-i "$input" \
		-map 0:v:0 -map 0:a -c copy \
		-avoid_negative_ts make_zero \
		-use_editlist 0 \
		"$output"
}
