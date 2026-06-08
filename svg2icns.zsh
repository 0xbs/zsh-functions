svg2icns() {
	local input="$1"
	local output="$2"

	if [[ -z "$input" ]]; then
		echo "Usage: svg2icns <input.svg> [output.icns]" >&2
		echo >&2
		echo "Converts a SVG to an ICNS icon." >&2
		return 1
	fi

	if [[ ! -f "$input" ]]; then
		echo "File not found: $input" >&2
		return 1
	fi

	if ! command -v magick >/dev/null 2>&1; then
		echo "Missing dependency: magick" >&2
		return 1
	fi

	if ! command -v iconutil >/dev/null 2>&1; then
		echo "Missing dependency: iconutil" >&2
		return 1
	fi

	if [[ -z "$output" ]]; then
		output="${input:r}.icns"
	fi

	local iconset="${output:r}.iconset"

	rm -rf "$iconset"
	mkdir -p "$iconset"

	local size double
	for size in 16 32 128 256 512; do
		magick -background none -density 1024 "$input" \
			-resize "${size}x${size}" \
			"$iconset/icon_${size}x${size}.png" || return 1

		double=$((size * 2))

		magick -background none -density 1024 "$input" \
			-resize "${double}x${double}" \
			"$iconset/icon_${size}x${size}@2x.png" || return 1
	done

	iconutil -c icns "$iconset" -o "$output" || return 1
	rm -rf "$iconset"

	echo "Created: $output"
}
