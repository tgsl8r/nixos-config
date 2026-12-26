# settings: floating tmux session of system TUIs, on its own server (tmux -L settings)
# so it stays out of `tmux ls`, attach and kill-server. Closing the window destroys the
# session. Super+M (dwl's spawnorfocus) focuses an open one; run directly, this does
# nothing while one is open.

APP_ID=settings
SOCKET=settings

# An attached client means the window is open
if [ -n "$(tmux -L "$SOCKET" list-clients 2>/dev/null)" ]; then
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
