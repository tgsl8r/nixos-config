
# Default step values
AUDIO_STEP=2
BRIGHTNESS_STEP=5
KB_BRIGHTNESS_STEP=1   # levels, not %: the ThinkPad backlight has 3 (0-2)

# OSD notification id, kept so each one replaces the last
OSD_ID_FILE="${XDG_RUNTIME_DIR:-/tmp}/tctl-osd-id"
BAR_WIDTH=20

# Nerd Font (Material Design) icons
ICON_VOL_HIGH=$'\U000F057E'
ICON_VOL_MED=$'\U000F0580'
ICON_VOL_LOW=$'\U000F057F'
ICON_VOL_MUTE=$'\U000F075F'
ICON_MIC=$'\U000F036C'
ICON_MIC_MUTE=$'\U000F036D'
ICON_BRIGHTNESS=$'\U000F00E0'
ICON_KBD=$'\U000F030C'

# osd ICON PERCENT [muted]: icon, bar and percentage; muted shows an empty bar
function osd {
	local icon=$1 pct=$2 muted=${3:-} filled label on off id
	if [ -n "$muted" ]; then
		filled=0
		label="mute"
	else
		filled=$(( (pct > 100 ? 100 : pct) * BAR_WIDTH / 100 ))
		label=$(printf '%3d%%' "$pct")
	fi
	on=$(printf '%*s' "$filled" '' | sed 's/ /━/g')
	off=$(printf '%*s' $((BAR_WIDTH - filled)) '' | sed 's/ /━/g')
	id=$(cat "$OSD_ID_FILE" 2>/dev/null)
	notify-send -p -a tctl ${id:+-r "$id"} "tctl" \
		"$icon  $on<span alpha=\"25%\">$off</span>  $label" >"$OSD_ID_FILE"
}

# Integer volume percent of a wpctl node ("Volume: 0.45" -> 45)
function volume_pct {
	wpctl get-volume "$1" | awk '{printf "%d", $2 * 100 + 0.5}'
}

function is_mute {
	wpctl get-volume "${1:-@DEFAULT_AUDIO_SINK@}" | grep MUTED >/dev/null
}

function osd_volume {
	local pct icon
	pct=$(volume_pct @DEFAULT_AUDIO_SINK@)
	if is_mute; then
		osd "$ICON_VOL_MUTE" "$pct" muted
		return
	fi
	if [ "$pct" -ge 66 ]; then
		icon=$ICON_VOL_HIGH
	elif [ "$pct" -ge 33 ]; then
		icon=$ICON_VOL_MED
	else
		icon=$ICON_VOL_LOW
	fi
	osd "$icon" "$pct"
}

function osd_mic {
	local pct
	pct=$(volume_pct @DEFAULT_AUDIO_SOURCE@)
	if is_mute @DEFAULT_AUDIO_SOURCE@; then
		osd "$ICON_MIC_MUTE" "$pct" muted
	else
		osd "$ICON_MIC" "$pct"
	fi
}

# osd_brightness ICON [brightnessctl args]: current level as a percent of max
function osd_brightness {
	local icon=$1 cur max
	shift
	cur=$(brightnessctl "$@" get)
	max=$(brightnessctl "$@" max)
	osd "$icon" $(( (cur * 100 + max / 2) / max ))
}

case "$1" in
    audio)
        case "$2" in
            up)
		if is_mute; then
			wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
		fi
                wpctl set-volume @DEFAULT_AUDIO_SINK@ ${AUDIO_STEP}%+
                osd_volume
                ;;
            down)
		if is_mute; then
			wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
		fi
                wpctl set-volume @DEFAULT_AUDIO_SINK@ ${AUDIO_STEP}%-
                osd_volume
                ;;
            mute)
                wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
                osd_volume
                ;;
            micmute)
                wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
                osd_mic
                ;;
            *)
                echo "Invalid subcommand. Use: up, down, mute, micmute"
                exit 1
                ;;
        esac
        ;;
    brightness)
        case "$2" in
            up)
                brightnessctl -q set ${BRIGHTNESS_STEP}%+
                osd_brightness "$ICON_BRIGHTNESS"
                ;;
            down)
                brightnessctl -q set ${BRIGHTNESS_STEP}%-
                osd_brightness "$ICON_BRIGHTNESS"
                ;;
            keyup)
                brightnessctl -q -d "*kbd_backlight" set ${KB_BRIGHTNESS_STEP}+
                osd_brightness "$ICON_KBD" -d "*kbd_backlight"
                ;;
            keydown)
                brightnessctl -q -d "*kbd_backlight" set ${KB_BRIGHTNESS_STEP}-
                osd_brightness "$ICON_KBD" -d "*kbd_backlight"
                ;;
            *)
                echo "Invalid command. Use: up, down, keyup, keydown"
                exit 1
                ;;
        esac
        ;;
    *)
        echo "Invalid command. Use: audio or brightness"
        exit 1
        ;;
esac
