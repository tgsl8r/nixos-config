# dropdown: toggle a drop-down terminal using the sway scratchpad.
# The first press starts it; later presses hide and show it.
# The for_window rule for app_id=Dropdown (~/.config/sway/config.d/keybinds)
# floats, sizes and positions it, and moves it to the scratchpad.

APP_ID=Dropdown

function exists {
	swaymsg -t get_tree | jq -e --arg id "$APP_ID" \
		'any(.. | objects; .app_id? == $id)' >/dev/null
}

function toggle {
	swaymsg "[app_id=\"$APP_ID\"] scratchpad show" >/dev/null
}

if exists; then
	toggle
	exit
fi

footclient --app-id "$APP_ID" &

# The rule hides the new window in the scratchpad; show it once it has mapped.
for _ in $(seq 30); do
	sleep 0.1
	if exists; then
		toggle
		exit
	fi
done
echo "dropdown: terminal did not appear" >&2
exit 1
