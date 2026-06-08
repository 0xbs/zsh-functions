ocrpdf() {
	local input="$1"
	local output="$2"

	if [[ -z "$input" ]]; then
		echo "Usage: ocrpdf <input.pdf> [output.pdf]" >&2
		echo >&2
		echo "ocrpdf runs ocrmypdf with custom parameters." >&2
		return 1
	fi

	if ! command -v ocrmypdf >/dev/null 2>&1; then
		echo "Missing dependency: ocrmypdf" >&2
		return 1
	fi

	if [[ -z "$output" ]]; then
		output="${input:r}.ocr.pdf"
	fi

	ocrmypdf \
		--force-ocr \
		--rotate-pages \
		--deskew \
		--output-type pdfa \
		--language "deu+eng" \
		"$input" \
		"$output"
}
