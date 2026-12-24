# Completion of emperor for bash
_emperor() {
	local word=${COMP_WORDS[COMP_CWORD]} command= skip= i db=/var/lib/emperor words=
	for ((i = 1; i < COMP_CWORD; i++)); do
		[ -z "$skip" ] || { skip=; continue; }
		case ${COMP_WORDS[i]} in
		--root) skip=1 ;;
		-*) ;;
		*) command=${COMP_WORDS[i]}; break ;;
		esac
	done
	if [ -n "$skip" ]; then
		mapfile -t COMPREPLY < <(compgen -d -- "$word")
		return
	fi
	case $word in
	-*) mapfile -t COMPREPLY < <(compgen -W '-y --yes --root --overwrite --unsigned --help --version' -- "$word"); return ;;
	esac
	case $command in
	'') words='update upgrade install remove autoremove list search info files owns check history channel clean' ;;
	install)
		case $word in
		.*|/*) mapfile -t COMPREPLY < <(compgen -f -X '!*.emperor.tar.zst' -- "$word"; compgen -d -- "$word"); return ;;
		esac
		[ ! -r "$db/index" ] || words=$(sed 1d "$db/index" | cut -f 1) ;;
	info) words=$( { [ ! -r "$db/index" ] || sed 1d "$db/index" | cut -f 1; ls "$db/installed"; } 2>/dev/null | sort -u) ;;
	remove|files|check|history) words=$(ls "$db/installed" 2>/dev/null) ;;
	owns) mapfile -t COMPREPLY < <(compgen -f -- "$word"); return ;;
	esac
	mapfile -t COMPREPLY < <(compgen -W "$words" -- "$word")
}
complete -o filenames -F _emperor emperor