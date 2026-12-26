# monocle: toggle the focused workspace between tabbed and its split layout, like
# dwm's monocle. Going in saves the tiled tree and flattens it, so every window is
# its own tab; coming out rebuilds the tree and its sizes. Windows closed meanwhile
# are dropped, new ones appended. Without a saved tree it gives one flat split.
# Commands target windows by con_id and never move focus until the end, so
# focus-driven tools (autotiling) don't act mid-rebuild.

MARK=_monocle
STATE_DIR=${XDG_RUNTIME_DIR:-/tmp}/monocle

# shellcheck disable=SC2016 # jq program, not shell expansions
LIB='
def leaf: .type == "con" and (.nodes | length) == 0;
def focused_ws: .nodes[].nodes[] | select(.type == "workspace")
	| select([.. | objects | .focused?] | any);
# Tiled tree as {id, w, h} leaves and {id, w, h, layout, children} splits.
# A split with one child is replaced by that child, so wrappers never pile up.
def shape: if leaf then {id, w: .rect.width, h: .rect.height}
	else (.nodes | map(shape)) as $c
		| if ($c | length) == 1 then $c[0]
		else {id, w: .rect.width, h: .rect.height, layout, children: $c} end end;
def leaves: if .children then .children[] | leaves else .id end;
def first: if .children then .children[0] | first else .id end;
# Drop windows not in $live
def prune($live): if .children then
		(.children | map(prune($live) | select(. != null))) as $c
		| if ($c | length) == 0 then null elif ($c | length) == 1 then $c[0]
		else . + {children: $c} end
	elif (.id | IN($live[])) then . else null end;
def layout_cmd: {splith: "splith", splitv: "splitv", tabbed: "tabbed", stacked: "stacking"}[.layout];
def split_cmd: if .layout == "splitv" or .layout == "stacked" then "v" else "h" end;
# Build a split whose first window is already in place: wrap that window in a new
# container (the root reuses the tabbed one), put the first window of each child after
# the previous one, then build the child splits
def build(wrap): first as $f
	| (if wrap then "[con_id=\($f)] split \(split_cmd); " else "" end)
		+ "[con_id=\($f)] layout \(layout_cmd)",
	([.children[] | first] as $s
		| range(1; $s | length) as $i
		| "[con_id=\($s[$i - 1])] mark --add '$MARK'; [con_id=\($s[$i])] move container to mark '$MARK'"),
	(.children[] | select(.children) | build(true));
# Sizes from saved $s onto rebuilt $t, along the axis of each split
def sizes($t): if .children and $t.children and (.children | length) == ($t.children | length) then
		(if .layout == "splith" or .layout == "splitv" then
			.layout as $l | range(0; (.children | length) - 1) as $i
			| "[con_id=\($t.children[$i].id)] resize set \(if $l == "splith"
				then "width \(.children[$i].w)" else "height \(.children[$i].h)" end) px"
		else empty end),
		(range(0; .children | length) as $i | .children[$i] | sizes($t.children[$i]))
	else empty end;
'

tree=$(swaymsg -t get_tree)

# Workspace id, focused node, whether already flat and tabbed, tiled windows
mapfile -t info < <(jq -r "$LIB"'
	focused_ws
	| [.nodes[] | .. | objects | select(leaf) | .id] as $leaves
	| .id, ([.. | objects | select(.focused) | .id][0]),
		([., (.nodes[] | .. | objects)]
			| any((.layout == "tabbed" or .layout == "stacked")
				and (.nodes | length) == ($leaves | length) and all(.nodes[]; leaf))),
		($leaves | join(" "))' <<<"$tree")

[ ${#info[@]} -eq 4 ] || exit 0
ws=${info[0]} id=${info[1]} flat=${info[2]}
read -ra leaves <<<"${info[3]}"
[ ${#leaves[@]} -gt 0 ] || exit 0
state=$STATE_DIR/$ws.json

if [ "$flat" = true ]; then
	# Saved tree, pruned to the windows still here, new windows appended
	saved=
	if [ -f "$state" ]; then
		saved=$(jq -c --argjson live "[$(IFS=,; echo "${leaves[*]}")]" "$LIB"'
			prune($live) as $s
			| [$live[] | select(IN([$s | select(. != null) | leaves][]) | not) | {id: .}] as $new
			| if $s == null then empty
			elif ($new | length) == 0 then $s
			elif $s.children then $s + {children: ($s.children + $new)}
			else {layout: "splith", children: ([$s] + $new)} end
			| select(.children)' "$state")
		rm -f "$state"
	fi
	if [ -z "$saved" ]; then
		swaymsg "[con_id=${leaves[0]}] focus; layout toggle split; [con_id=$id] focus" >/dev/null
		exit
	fi

	cmds=$(jq -r "$LIB"'build(false)' <<<"$saved")
	swaymsg "${cmds//$'\n'/; }; unmark $MARK" >/dev/null

	cmds=$(swaymsg -t get_tree | jq -r --argjson s "$saved" "$LIB"'focused_ws | shape as $t | $s | sizes($t)')
	swaymsg "${cmds:+${cmds//$'\n'/; }; }[con_id=$id] focus" >/dev/null
	exit
fi

# Save the tree, then chain each window after the previous one so all end up
# beside the first; sway removes the emptied splits. Then tab that container.
mkdir -p "$STATE_DIR"
jq -c "$LIB"'focused_ws | shape' <<<"$tree" >"$state"

cmd=
for ((i = 1; i < ${#leaves[@]}; i++)); do
	cmd+="[con_id=${leaves[i - 1]}] mark --add $MARK; "
	cmd+="[con_id=${leaves[i]}] move container to mark $MARK; "
done
cmd+="unmark $MARK; [con_id=${leaves[0]}] focus; layout tabbed; [con_id=$id] focus"
swaymsg "$cmd" >/dev/null
