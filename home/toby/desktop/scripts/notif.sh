# notif: notification controls (wraps makoctl) and a system info notification.

# Where the id of the last info notification is kept, so a new one replaces it
INFO_ID_FILE="${XDG_RUNTIME_DIR:-/tmp}/notif-info-id"
BATTERY=/sys/class/power_supply/BAT0
AC=/sys/class/power_supply/AC
BAR_WIDTH=10

# Nerd Font (Material Design) icons
ICON_BAT_CHARGING=$'\U000F0084'
ICON_BAT_EMPTY=$'\U000F008E'
ICON_BAT_FULL=$'\U000F0079'
# battery_10 .. battery_90
ICON_BAT_LEVELS=($'\U000F007A' $'\U000F007B' $'\U000F007C' $'\U000F007D' $'\U000F007E' $'\U000F007F' $'\U000F0080' $'\U000F0081' $'\U000F0082')
ICON_PLUG=$'\U000F06A5'
ICON_PERF=$'\U000F04C5'
ICON_BAL=$'\U000F0F85'
ICON_SAVE=$'\U000F0F86'
ICON_VOL_HIGH=$'\U000F057E'
ICON_VOL_MED=$'\U000F0580'
ICON_VOL_LOW=$'\U000F057F'
ICON_VOL_MUTE=$'\U000F075F'
ICON_MIC=$'\U000F036C'
ICON_MIC_MUTE=$'\U000F036D'
ICON_WIFI_1=$'\U000F091F'
ICON_WIFI_2=$'\U000F0922'
ICON_WIFI_3=$'\U000F0925'
ICON_WIFI_4=$'\U000F0928'
ICON_ETHERNET=$'\U000F0200'
ICON_NET_OFF=$'\U000F0319'
ICON_BT=$'\U000F00AF'
ICON_BT_CONNECTED=$'\U000F00B1'
ICON_BT_OFF=$'\U000F00B2'
ICON_MONITOR=$'\U000F0379'
ICON_WS=$'\U000F0763'
ICON_WS_FOCUSED=$'\U000F0764'
ICON_WS_URGENT=$'\U000F0027'

# Escape text for Pango markup
function esc {
	sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' <<<"$1"
}

# bar PERCENT [empty]: fixed-width bar and padded percentage (empty bar, "mute" label)
function bar {
	local pct=$1 filled label on off
	if [ -n "${2:-}" ]; then
		filled=0
		label="mute"
	else
		filled=$(( (pct > 100 ? 100 : pct) * BAR_WIDTH / 100 ))
		label=$(printf '%3d%%' "$pct")
	fi
	on=$(printf '%*s' "$filled" '' | sed 's/ /━/g')
	off=$(printf '%*s' $((BAR_WIDTH - filled)) '' | sed 's/ /━/g')
	printf '%s<span alpha="25%%">%s</span>  %s' "$on" "$off" "$label"
}

function info_clock {
	date '+%a %d %b %Y  %H:%M'
}

function info_battery {
	[ -r "$BATTERY/capacity" ] || return
	local capacity status icon plug=""
	capacity=$(<"$BATTERY/capacity")
	status=$(<"$BATTERY/status")
	if [ "$status" = Charging ]; then
		icon=$ICON_BAT_CHARGING
	elif [ "$capacity" -ge 95 ]; then
		icon=$ICON_BAT_FULL
	elif [ "$capacity" -lt 10 ]; then
		icon=$ICON_BAT_EMPTY
	else
		icon=${ICON_BAT_LEVELS[capacity / 10 - 1]}
	fi
	[ "$(cat "$AC/online" 2>/dev/null)" = 1 ] && plug="  $ICON_PLUG"
	echo "$icon  $(bar "$capacity")  ${status,,}$plug"
}

# TLP profile; "auto" unless picked by hand (TLP's manual mode file)
function info_power {
	local profile icon mode=auto
	profile=$(tlpctl get 2>/dev/null) || return
	case $profile in
	performance) icon=$ICON_PERF ;;
	balanced) icon=$ICON_BAL ;;
	*) icon=$ICON_SAVE ;;
	esac
	[ -e /run/tlp/manual_mode ] && mode=manual
	echo "$icon  $profile ($mode)"
}

function info_audio {
	local out pct icon mic
	out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null) || return
	pct=$(awk '{printf "%d", $2 * 100 + 0.5}' <<<"$out")
	if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q MUTED; then
		mic=$ICON_MIC_MUTE
	else
		mic=$ICON_MIC
	fi
	if grep -q MUTED <<<"$out"; then
		echo "$ICON_VOL_MUTE  $(bar "$pct" empty)  $mic"
		return
	fi
	if [ "$pct" -ge 66 ]; then
		icon=$ICON_VOL_HIGH
	elif [ "$pct" -ge 33 ]; then
		icon=$ICON_VOL_MED
	else
		icon=$ICON_VOL_LOW
	fi
	echo "$icon  $(bar "$pct")  $mic"
}

function info_network {
	local dev link ssid dbm signal icon found=""
	# Links with a default route, preferred (lowest metric) first
	for dev in $(ip -j route show default | jq -r 'sort_by(.metric // 0) | .[].dev' | awk '!seen[$0]++'); do
		found=1
		if [ ! -d "/sys/class/net/$dev/wireless" ]; then
			echo "$ICON_ETHERNET  wired ($(esc "$dev"))"
			continue
		fi
		link=$(iw dev "$dev" link 2>/dev/null)
		ssid=$(awk -F': ' '/^\s*SSID:/ {print $2; exit}' <<<"$link")
		dbm=$(awk '/^\s*signal:/ {print $2; exit}' <<<"$link")
		# dBm to %, as NetworkManager does: -100 dBm = 0%, -50 dBm = 100%
		signal=$(( 2 * (${dbm:--100} + 100) ))
		signal=$(( signal < 0 ? 0 : signal > 100 ? 100 : signal ))
		if [ "$signal" -ge 75 ]; then icon=$ICON_WIFI_4
		elif [ "$signal" -ge 50 ]; then icon=$ICON_WIFI_3
		elif [ "$signal" -ge 25 ]; then icon=$ICON_WIFI_2
		else icon=$ICON_WIFI_1
		fi
		echo "$icon  $(bar "$signal")  $(esc "${ssid:-$dev}")"
	done
	[ -n "$found" ] || echo "$ICON_NET_OFF  disconnected"
}

function info_bluetooth {
	command -v bluetoothctl >/dev/null || return
	local devices
	bluetoothctl show 2>/dev/null | grep -q "Powered: yes" || { echo "$ICON_BT_OFF  off"; return; }
	# "Device AA:BB:.. Name" -> "Name"
	devices=$(bluetoothctl devices Connected 2>/dev/null | cut -d' ' -f3- | paste -sd ',' | sed 's/,/, /g')
	if [ -n "$devices" ]; then
		echo "$ICON_BT_CONNECTED  $(esc "$devices")"
	else
		echo "$ICON_BT  on"
	fi
}

function info_workspaces {
	[ -n "$SWAYSOCK" ] || return
	# One line per output: filled square focused, faded filled visible elsewhere,
	# outline otherwise, alert box urgent
	swaymsg -t get_workspaces -r | jq -r \
		--arg mon "$ICON_MONITOR" --arg ws "$ICON_WS" \
		--arg focused "$ICON_WS_FOCUSED" --arg urgent "$ICON_WS_URGENT" '
		group_by(.output)[]
		| "\($mon)  \(.[0].output)  " + (map(
			(if .urgent then $urgent
			 elif .focused then $focused
			 elif .visible then "<span alpha=\"50%\">\($focused)</span>"
			 else $ws end)
			+ " " + (.name | gsub("&"; "&amp;") | gsub("<"; "&lt;"))
		) | join("  "))'
}

function info {
	local body id
	body=$(
		info_battery
		info_power
		info_audio
		info_network
		info_bluetooth
		info_workspaces
	)
	id=$(cat "$INFO_ID_FILE" 2>/dev/null)
	notify-send -p -a notif ${id:+-r "$id"} "$(info_clock)" "$body" >"$INFO_ID_FILE"
}

case "$1" in
	show)
		# Bring back the most recently dismissed notification
		makoctl restore
		;;
	dismiss)
		makoctl dismiss
		;;
	clear)
		makoctl dismiss --all
		;;
	history)
		makoctl history
		;;
	info)
		info
		;;
	*)
		echo "Invalid command. Use: show, dismiss, clear, history, info"
		exit 1
		;;
esac
