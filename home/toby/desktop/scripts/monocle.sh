# monocle: toggle the focused workspace's top level between split and tabbed,
# like dwm's monocle. Nested splits stay inside their tab.
# `layout` on a focused workspace sets the workspace's own layout, so climb to it
# with `focus parent`, toggle, then refocus the original window.

# "<depth below the workspace> <con_id>" of the focused node
read -r depth id < <(swaymsg -t get_tree | jq -r '
	def find(d): if .focused then "\(d) \(.id)"
		else ((.nodes // []) + (.floating_nodes // []))[] | find(d + 1) end;
	.nodes[].nodes[] | select(.type == "workspace") | find(0)')

[ -n "$id" ] || exit 0

cmd=
for ((i = 0; i < depth; i++)); do cmd+="focus parent; "; done
swaymsg "${cmd}layout toggle split tabbed; [con_id=$id] focus" >/dev/null
