# bm: buku bookmarks with fzf (terminal) and fuzzel (menu). `bm help` for usage.

usage() {
	cat <<'EOF'
bm: buku bookmark helper

  bm [find] [QUERY]     fzf over all bookmarks; Enter opens the selection
  bm tag [TAG...]       pick tags (Tab for several), browse bookmarks with all of them
  bm read               reading queue (to-read), oldest first
  bm add [URL]          add URL (default: clipboard); pick tags interactively
  bm edit               pick bookmarks and edit them in $EDITOR
  bm rm                 pick bookmarks and delete them
  bm menu [--print]     fuzzel picker; opens the choice, or prints its URL
  bm tags               tags with counts
  bm stats              totals by type tag and to-read
  bm backup             copy the database and a Markdown export to
                        $XDG_DATA_HOME/buku/backups

fzf keys: Enter open, Tab select, ctrl-y copy URL, ctrl-e edit, ctrl-d delete,
          ctrl-r (read only) mark read: drop to-read, keep the bookmark
add --menu [--title T] URL: tag prompt in fuzzel, no web fetch when a title
  is given (used by qutebrowser). Exit 0 added, 2 already saved, 3 cancelled.
EOF
}

TYPES=(article docs reference tutorial course book tool library video community shop)
DATA=${XDG_DATA_HOME:-$HOME/.local/share}/buku

json() {
	# An empty database prints a notice, not JSON
	local out
	out=$(buku --nostdin -p -j --np 2>/dev/null) || true
	if printf '%s' "$out" | jq -e 'type == "array"' >/dev/null 2>&1; then
		printf '%s' "$out"
	else
		echo '[]'
	fi
}

# Lines "index<TAB>url<TAB>display" for: all | read | tag TAG...
list() {
	local mode=$1
	shift
	json | jq -r --arg mode "$mode" --args '
		def tags: .tags | split(",") | map(select(. != ""));
		.[]
		| select(
			if $mode == "read" then tags | index("to-read")
			elif $mode == "tag" then (tags) as $t | all($ARGS.positional[]; . as $x | $t | index($x))
			else true end)
		| [(.index | tostring), .uri,
		   ((.title | if . == "" then "(no title)" else . end)
		    + "  " + (tags | map("#" + .) | join(" "))
		    + "  " + (.uri | sub("^[a-z]+://(www\\.)?"; "") | sub("/.*"; "")))]
		| @tsv' "$@"
}

open_urls() {
	local u
	while IFS= read -r u; do
		[ -n "$u" ] && setsid -f xdg-open "$u" >/dev/null 2>&1
	done
}

# fzf over list MODE ARGS; prints the chosen URLs
pick() {
	local self binds
	self=$(command -v "$0" || echo "$0")
	binds=(
		--bind "ctrl-y:execute-silent(printf '%s' {2} | wl-copy)+bell"
		--bind "ctrl-e:execute(buku --nostdin -w {1})+reload($self _list $*)"
		--bind "ctrl-d:execute($self _rm {+1})+reload($self _list $*)"
	)
	[ "$1" = read ] && binds+=(--bind "ctrl-r:execute-silent($self _done {+1})+reload($self _list $*)")
	list "$@" | fzf --multi --delimiter '\t' --with-nth 3 --query "${QUERY:-}" \
		--preview 'buku --nostdin -p {1}' --preview-window 'down,5,wrap' \
		--header 'enter open · tab select · ^y copy · ^e edit · ^d delete' \
		"${binds[@]}" | cut -f2
}

# Delete indices after confirmation; highest first so the rest keep their index
rm_idx() {
	[ $# -gt 0 ] || return 0
	buku --nostdin -p "$@" -f 30 --nc
	local ans
	read -r -p "Delete $# bookmark(s)? [y/N] " ans </dev/tty
	case $ans in
	y | Y) printf '%s\n' "$@" | sort -rn | xargs buku --nostdin --tacit -d >/dev/null ;;
	esac
}

# Tag picker: choose tags one at a time (or type new ones, comma-separated)
# until "save". UI is fzf, or fuzzel with --menu. Prints the tags.
pick_tags() {
	local ui=$1 chosen="" choice all
	all=$(
		{
			printf '%s\n' "${TYPES[@]}"
			json | jq -r '[.[].tags | split(",")[] | select(. != "")] | group_by(.) | sort_by(-length) | .[][0]'
		} | awk '!seen[$0]++'
	)
	while :; do
		local head="» save: ${chosen:-(no tags)}"
		if [ "$ui" = menu ]; then
			choice=$(printf '%s\n%s\n' "$head" "$all" |
				fuzzel --dmenu --prompt "tags: " --width 60 --lines 20) || return 3
		else
			choice=$(printf '%s\n%s\n' "$head" "$all" |
				fzf --prompt "tags: " --header 'enter add · type new tags (comma-separated) · esc cancel' \
					--bind 'enter:accept-or-print-query' | tail -n1) || return 3
		fi
		case $choice in
		"» save"*) break ;;
		"") continue ;;
		esac
		chosen=${chosen:+$chosen,}$choice
	done
	# Lowercase, trim, dedupe; article implies to-read
	printf '%s' "$chosen" | tr ',' '\n' | sed 's/^ *//; s/ *$//' | tr '[:upper:]' '[:lower:]' |
		awk 'NF && !seen[$0]++ { print } $0 == "article" { a = 1 } $0 == "to-read" { r = 1 } END { if (a && !r) print "to-read" }' |
		paste -sd,
}

cmd_add() {
	local menu=0 title="" url=""
	while [ $# -gt 0 ]; do
		case $1 in
		--menu) menu=1 ;;
		--title) title=$2; shift ;;
		*) url=$1 ;;
		esac
		shift
	done
	[ -n "$url" ] || url=$(wl-paste --no-newline 2>/dev/null || true)
	case $url in
	http://* | https://*) ;;
	*) echo "Not a URL: ${url:-(empty)}"; return 1 ;;
	esac
	if json | jq -e --arg u "$url" 'any(.[]; .uri == $u)' >/dev/null; then
		echo "Already saved: $url"
		return 2
	fi

	local tags rc=0
	tags=$(pick_tags "$([ $menu = 1 ] && echo menu || echo term)") || rc=$?
	[ $rc = 0 ] || { echo "Cancelled"; return 3; }

	local args=(--nostdin --tacit -a "$url")
	[ -n "$tags" ] && args+=(--tag "$tags")
	if [ -n "$title" ]; then
		args+=(--offline --title "$(printf '%s' "$title" | tr -s '\n\t' '  ')")
	fi
	if buku "${args[@]}" >/dev/null 2>&1; then
		echo "Bookmarked: ${title:-$url}${tags:+ [$tags]}"
	else
		echo "buku failed to add $url"
		return 1
	fi
}

cmd_menu() {
	local url
	url=$(list all | fuzzel --dmenu --prompt "bookmark: " --with-nth 3 --accept-nth 2 \
		--anchor center --width 150 --lines 30 --counter) || return 0
	[ -n "$url" ] || return 0
	if [ "${1:-}" = --print ]; then
		printf '%s\n' "$url"
	else
		printf '%s\n' "$url" | open_urls
	fi
}

# Lines "tag<TAB>count", most used first
tag_counts() {
	json | jq -r '[.[].tags | split(",")[] | select(. != "")] | group_by(.) | sort_by(-length) | .[] | "\(.[0])\t\(length)"'
}

# Header for the tag picker: bookmarks matching all selected tags
count_tags() {
	if [ "${FZF_SELECT_COUNT:-0}" = 0 ]; then
		echo "tab: select tags · enter: browse"
	else
		echo "$# tag(s): $(list tag "$@" | wc -l) bookmarks"
	fi
}

cmd_tag() {
	local tags=("$@") self
	self=$(command -v "$0" || echo "$0")
	if [ ${#tags[@]} = 0 ]; then
		mapfile -t tags < <(tag_counts |
			awk -F'\t' '{ printf "%s\t%-30s %5d\n", $1, $1, $2 }' |
			fzf --multi --delimiter '\t' --with-nth 2 --prompt "tags: " \
				--header "$(count_tags)" --bind "multi:transform-header($self _count {+1})" | cut -f1)
		[ ${#tags[@]} -gt 0 ] || return 0
	fi
	pick tag "${tags[@]}" | open_urls
}

cmd_backup() {
	local dir=$DATA/backups stamp
	stamp=$(date +%Y%m%d-%H%M%S)
	mkdir -p "$dir"
	sqlite3 "$DATA/bookmarks.db" ".backup '$dir/bookmarks-$stamp.db'"
	buku --nostdin --tacit -e "$dir/bookmarks-$stamp.md" >/dev/null
	echo "Saved $dir/bookmarks-$stamp.{db,md}"
}

cmd=${1:-find}
[ $# -gt 0 ] && shift
case $cmd in
find) QUERY="$*" pick all | open_urls ;;
tag) cmd_tag "$@" ;;
read) pick read | open_urls ;;
add) cmd_add "$@" ;;
edit)
	mapfile -t idx < <(list all | fzf --multi --delimiter '\t' --with-nth 3 --preview 'buku --nostdin -p {1}' | cut -f1)
	for i in "${idx[@]}"; do buku --nostdin -w "$i"; done
	;;
rm)
	mapfile -t idx < <(list all | fzf --multi --delimiter '\t' --with-nth 3 --preview 'buku --nostdin -p {1}' | cut -f1)
	rm_idx "${idx[@]}"
	;;
menu) cmd_menu "$@" ;;
tags)
	tag_counts | awk -F'\t' '{ printf "%-30s %5d\n", $1, $2 }'
	;;
stats)
	json | jq -r --arg types "${TYPES[*]}" '
		def tags: .tags | split(",");
		"total\t\(length)",
		"to-read\t\(map(select(tags | index("to-read"))) | length)",
		"untyped\t\(map(select((tags) as $t | ($types | split(" ")) | all(. as $x | $t | index($x) | not))) | length)",
		(($types | split(" "))[] as $ty | "\($ty)\t\(map(select(tags | index($ty))) | length)")'
	;;
backup) cmd_backup ;;
# Internal, for fzf bindings
_list) list "$@" ;;
_rm) rm_idx "$@" ;;
_count) count_tags "$@" ;;
_done) [ $# -gt 0 ] && buku --nostdin --tacit -u "$@" --tag - to-read >/dev/null ;;
help | -h | --help) usage ;;
*) usage; exit 1 ;;
esac
