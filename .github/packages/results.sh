#!/bin/bash
# Puts the results of a run into the branch build-results.
#
#   results.sh NEW BRANCH COMMIT
#
# NEW has one text file for every recipe, the files are only copied.
set -euo pipefail
export LC_ALL=C

new=$(cd "$1" && pwd)
name=${2#packages/}
commit=$3
case $name in ''|*[!a-z0-9-]*) echo "not a valid branch: $2" >&2; exit 1 ;; esac
recipes=$PWD/recipes
work=$(mktemp -d)
address=https://github.com/$GITHUB_REPOSITORY.git

git_() {
	git -c user.name=DamiOderSowas -c user.email=97002457+DamiOderSowas@users.noreply.github.com \
		-c credential.helper= -c "credential.helper=!f() { echo username=x-access-token; echo \"password=\$GH_TOKEN\"; }; f" "$@"
}

for try in 1 2 3 4 5 6; do
	rm -rf "$work/tree"
	if git_ ls-remote --exit-code --heads "$address" build-results > /dev/null; then
		git_ clone -q --depth 1 --branch build-results "$address" "$work/tree"
	else
		git init -q -b build-results "$work/tree"
	fi
	cd "$work/tree"
	mkdir -p "$name"
	for file in "$new"/*.txt; do
		[ -f "$file" ] && [ ! -L "$file" ] || continue
		base=${file##*/}
		case $base in [!a-z0-9]*|*[!a-z0-9+._-]*) continue ;; esac
		head -c 60000 "$file" > "$name/$base"
	done
	for file in "$name"/*.txt; do
		base=${file##*/}
		[ -d "$recipes/${base%.txt}" ] || rm -f "$file"
	done
	{
		echo "commit $commit"
		echo "ok $(grep -lx 'status: ok' "$name"/*.txt 2>/dev/null | wc -l), failed $(grep -lx 'status: failed' "$name"/*.txt 2>/dev/null | wc -l)"
		echo
		for file in "$name"/*.txt; do
			[ -f "$file" ] || continue
			base=${file##*/}
			echo "$(sed -n '1s/^status: //p' "$file") ${base%.txt} $(sed -n '2s/^version: //p' "$file") $(sed -n '3s/^failed at: /failed at: /p' "$file")"
		done | sort
	} > "$name.summary"
	git add -A
	git diff --cached --quiet || git_ commit -q -m "Results of $name at $(echo "$commit" | cut -c 1-12)"
	! git_ push -q "$address" HEAD:build-results || exit 0
	sleep $((try * 5))
done
echo "cannot store the results" >&2
exit 1
