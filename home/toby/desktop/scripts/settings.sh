# settings: floating tmux session of system TUIs, on its own server (tmux -L settings)
# so it stays out of `tmux ls`, attach and kill-server. Focuses it if already open;
# closing the window destroys the session.

APP_ID=settings
SOCKET=settings

if swaymsg -t get_tree | jq -e --arg id "$APP_ID" \
	'any(.. | objects; .app_id? == $id)' >/dev/null; then
	swaymsg "[app_id=\"$APP_ID\"] focus" >/dev/null
	exit
fi

# No window, so any session left on the socket is stale
tmux -L "$SOCKET" kill-server 2>/dev/null || true

# -E: the panes get this script's PATH (runtimeInputs), not the foot server's
exec footclient -E --app-id "$APP_ID" tmux -L "$SOCKET" \
	new-session -s settings -n Btop btop \; \
	set-option destroy-unattached on \; \
	new-window -n Systemd systemctl-tui \; \
	new-window -n Audio wiremix \; \
	new-window -n Wifi impala \; \
	new-window -n Bluetooth bluetui \; \
	select-window -t Btop
