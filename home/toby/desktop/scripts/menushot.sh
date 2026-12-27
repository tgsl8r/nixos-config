# menushot: screenshot menu. Pick the area (focused output, selection), then copy, edit or save.
# `menushot AREA [ACTION]` skips the menus, e.g. `menushot selection copy`.

dir=${XDG_PICTURES_DIR:-$HOME/Pictures}/screenshots

# Nerd Font (Material Design) icons
focused=$'\U000F0379 Focused'
selection=$'\U000F0A6D Selection'
copy=$'\U000F018F Copy'
edit=$'\U000F03EB Edit'
save=$'\U000F0193 Save'
prompt=$'\U000F0E51 '

# menu OPTION...: fuzzel list sized to the options
function menu {
	printf '%s\n' "$@" | fuzzel -d -w 14 -l $# -p "$prompt"
}

function notify {
	notify-send -a menushot "$@"
}

area=$1
action=$2
shown=""

if [ -z "$area" ]; then
	shown=1
	case $(menu "$focused" "$selection") in
	"$focused") area=focused ;;
	"$selection") area=selection ;;
	*) exit 1 ;;
	esac
fi

if [ -z "$action" ]; then
	shown=1
	case $(menu "$copy" "$edit" "$save") in
	"$copy") action=copy ;;
	"$edit") action=edit ;;
	"$save") action=save ;;
	*) exit 1 ;;
	esac
fi

case $area in
focused)
	# Focused output only (dwl's status, see dwl-startup), else every output side by side
	output=$(awk '$2 == "selmon" && $3 == 1 {print $1}' "${XDG_RUNTIME_DIR:-/run/user/$UID}/dwl/status" 2>/dev/null)
	# Let the menu disappear before grabbing the screen
	[ -n "$shown" ] && sleep 0.2
	grim_args=()
	if [ -n "$output" ]; then grim_args=(-o "$output"); fi
	;;
selection)
	geometry=$(slurp -d) || exit 1
	grim_args=(-g "$geometry")
	;;
*)
	echo "Invalid area. Use: focused, selection" >&2
	exit 1
	;;
esac

case $action in
copy)
	grim "${grim_args[@]}" - | wl-copy --type image/png &&
		notify "Screenshot copied" "$area to clipboard"
	;;
edit)
	mkdir -p "$dir"
	grim "${grim_args[@]}" - | satty --filename -
	;;
save)
	mkdir -p "$dir"
	file="$dir/$area-$(date '+%Y%m%d-%H%M%S').png"
	grim "${grim_args[@]}" "$file" || exit 1
	# Clicking the notification opens the file; wait for that in the background
	(
		[ "$(notify -A default=Open "Screenshot saved" "${file/#"$HOME"/"~"}")" = default ] &&
			xdg-open "$file"
	) &
	;;
*)
	echo "Invalid action. Use: copy, edit, save" >&2
	exit 1
	;;
esac
