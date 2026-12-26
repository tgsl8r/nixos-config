# dwl-startup: dwl's -s command. Hands the session environment to systemd and D-Bus,
# starts dwl-session.target, then keeps dwl's status in $XDG_RUNTIME_DIR/dwl/status.
#
# dwl prints, on stdin, 7 lines per output ("<output> title|appid|fullscreen|floating|
# selmon|tags|layout ...") for every output on each change. The file holds the latest
# full set. dwl blocks while this pipe is full, so never wait on anything before reading.

dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
systemctl --user start --no-block dwl-session.target

dir=$XDG_RUNTIME_DIR/dwl
mkdir -p "$dir"
batch=
seen=" "
while IFS= read -r line; do
	output=${line%% *}
	field=${line#* }
	field=${field%% *}
	if [[ $field == title ]]; then
		# An output seen again starts the next set
		if [[ $seen == *" $output "* ]]; then
			batch=
			seen=" "
		fi
		seen+="$output "
	fi
	batch+=$line$'\n'
	if [[ $field == layout ]]; then
		printf '%s' "$batch" >"$dir/status.tmp"
		mv -f "$dir/status.tmp" "$dir/status"
	fi
done
