loc() {
	if [[ -z "$1" ]]; then
		echo "Usage: loc <ext>" >&2
		echo >&2
		echo "Print number of non-empty lines in all *.<ext>" >&2
		return 1
	fi

	find . -name "*.$1" -type f -print0 \
		| xargs -0 grep -hve '^[[:space:]]*$' \
		| wc -l
}

locgit() {
	if [[ -z "$1" ]]; then
		echo "Usage: loc <ext>" >&2
		echo >&2
		echo "Print number of non-empty lines in all git tracked *.<ext>" >&2
		return 1
	fi

	git ls-files "*.$1" \
		| xargs grep -hve '^[[:space:]]*$' \
		| wc -l
}
