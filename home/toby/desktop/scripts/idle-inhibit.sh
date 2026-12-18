# idle-inhibit: toggle idle handling. When on, the screen doesn't lock, blank or
# suspend on idle, but it still locks before any suspend (lid, menusys).
# Switches between two user units that conflict with each other:
#   swayidle.service      normal idle handling (~/.config/swayidle/config)
#   idle-inhibit.service  swayidle with only the lock-before-sleep events
# Every session starts with swayidle.service (idle-inhibit.service isn't enabled).

function is_on {
	systemctl --user --quiet is-active idle-inhibit.service
}

function on {
	systemctl --user start idle-inhibit.service
	notify-send -a idle-inhibit "Idle inhibit on" "Idle lock, screen off and suspend disabled"
}

function off {
	systemctl --user start swayidle.service
	notify-send -a idle-inhibit "Idle inhibit off" "Idle handling restored"
}

case "${1:-toggle}" in
	toggle)
		if is_on; then off; else on; fi
		;;
	on)
		on
		;;
	off)
		off
		;;
	status)
		is_on && echo on || echo off
		;;
	*)
		echo "Invalid command. Use: toggle, on, off, status"
		exit 1
		;;
esac
