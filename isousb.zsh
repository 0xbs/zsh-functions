isousb() {
	local input="${1:-}"

	if [[ -z "$input" ]]; then
		echo "Usage: isousb <input.iso>" >&2
		echo >&2
		echo "isousb writes iso images to an external disk." >&2
		return 1
	fi

	input="${input/#\~/$HOME}"

	if [[ ! -f "$input" ]]; then
		echo "File not found: $input" >&2
		return 1
	fi

	if ! command -v diskutil >/dev/null 2>&1; then
		echo "Missing dependency: diskutil" >&2
		return 1
	fi

	local disk rawdisk answer

	echo "External physical devices:"
	echo
	diskutil list external physical
	echo

	printf "Which drive do you want to use? [diskX] "
	read -r disk

	if [[ -z "$disk" ]]; then
		echo "Aborted." >&2
		return 1
	fi

	if [[ ! "$disk" =~ ^disk[0-9]+$ ]]; then
		echo "Invalid disk identifier: $disk" >&2
		return 1
	fi

	rawdisk="r${disk}"

	echo
	echo "Image:  $input"
	echo "Target: /dev/$disk"
	echo "Raw:    /dev/$rawdisk"
	echo

	diskutil info "/dev/$disk" || return 1
	echo
	diskutil list "/dev/$disk" || return 1
	echo

	printf "Write %s to /dev/%s and destroy all data on this disk? [y/N] " "$input" "$disk"
	read -r answer

	case "$answer" in
		y|Y|yes|YES)
			;;
		*)
			echo "Aborted."
			return 1
			;;
	esac

	echo
	echo "Unmounting /dev/$disk ..."
	diskutil unmountDisk force "/dev/$disk" || return 1

	echo
	echo "Starting block write ..."
	echo "Tip: press Ctrl+T to show dd progress on macOS."
	echo

	sudo dd if="$input" of="/dev/$rawdisk" bs=4m || return 1

	echo
	echo "Syncing ..."
	sync

	echo "Ejecting /dev/$disk ..."
	diskutil eject "/dev/$disk" >/dev/null || return 1

	echo "Done."
}
