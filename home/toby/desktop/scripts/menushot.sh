# menushot: screenshot menu. Pick the area (screen, window, selection), then copy, edit or save.
# `menushot AREA [ACTION]` skips the menus, e.g. `menushot selection copy`.

dir=${XDG_PICTURES_DIR:-$HOME/Pictures}/screenshots

# Nerd Font (Material Design) icons
screen=$'\U000F0379 Screen'
window=$'\U000F05AF Window'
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
	case $(menu "$screen" "$window" "$selection") in
	"$screen") area=screen ;;
	"$window") area=window ;;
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
screen)
	# Focused output only, not every output side by side
	output=$(swaymsg -t get_outputs -r | jq -r '.[] | select(.focused) | .name')
	# Let the menu disappear before grabbing the screen
	[ -n "$shown" ] && sleep 0.2
	grim_args=(-o "$output")
	;;
window)
	# Click a visible window
	geometry=$(swaymsg -t get_tree -r |
		jq -r '.. | objects | select(.pid? and .visible) | .rect | "\(.x),\(.y) \(.width)x\(.height)"' |
		slurp -r) || exit 1
	grim_args=(-g "$geometry")
	;;
selection)
	geometry=$(slurp -d) || exit 1
	grim_args=(-g "$geometry")
	;;
*)
	echo "Invalid area. Use: screen, window, selection" >&2
	exit 1
	;;
esac

case $action in
copy)
	grim "${grim_args[@]}" - | wl-copy --type image/png &&
		notify "Screenshot copied" "$area to clipboard"
	;;
edit)
	grim "${grim_args[@]}" - | swappy -f -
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
