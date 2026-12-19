#### Options ###
power_off=$'\U000F0425 Shutdown'
reboot=$'\U000F0709 Reboot'
lock_screen=$'\U000F033E Lock Screen'
suspend=$'\U000F0904 Suspend'
hibernate=$'\U000F04B2 Hibernate'
log_out=$'\U000F0343 Log Out'
if [ "$(idle-inhibit status)" = on ]; then
    idle_inhibit="󰅶 Idle Inhibit: on"
else
    idle_inhibit="󰾪 Idle Inhibit: off"
fi
full_charge=$'\U000F0085 Full Charge'

# Current TLP profile; "auto" unless picked by hand (TLP's manual mode file)
profile=$(tlpctl get 2>/dev/null || echo "?")
if [ -e /run/tlp/manual_mode ]; then mode=manual; else mode=auto; fi
power_profile=$'\U000F04C5'" Power Profile: $profile ($mode)"

perf=$'\U000F04C5 Performance'
bal=$'\U000F0F85 Balanced'
save=$'\U000F0F86 Power Saver'
auto=$'\U000F006A Auto (AC/battery)'

# menu WIDTH OPTION...: fuzzel list sized to the options
function menu {
    local width=$1
    shift
    printf '%s\n' "$@" | fuzzel -d -w "$width" -l $#
}

function notify {
    notify-send -a menusys "$@"
}

function profile_menu {
    local chosen
    chosen=$(menu 20 "$perf" "$bal" "$save" "$auto") || return
    case $chosen in
        "$perf") tlpctl set performance ;;
        "$bal") tlpctl set balanced ;;
        "$save") tlpctl set power-saver ;;
        # sudo rule in hosts/malevich/power.nix
        "$auto") power auto >/dev/null || { notify "Power profile" "auto failed (sudo rule?)"; return 1; } ;;
        *) return 1 ;;
    esac && notify "Power profile" "$(tlpctl get) ($([ "$chosen" = "$auto" ] && echo auto || echo manual))"
}

chosen=$(menu 28 "$power_off" "$reboot" "$suspend" "$hibernate" "$log_out" "$lock_screen" \
    "$idle_inhibit" "$power_profile" "$full_charge")
case $chosen in
    "$lock_screen")
        lock
        ;;
    "$power_off")
        systemctl poweroff
        ;;
    "$reboot")
        systemctl reboot
        ;;
    # -fork-on-lock: lock returns once the screen is locked (plain waylock only
    # returns after unlocking, so the suspend would never happen while away).
    "$suspend")
        lock -fork-on-lock && systemctl suspend
        ;;
    "$hibernate")
        lock -fork-on-lock && systemctl hibernate
        ;;
    "$idle_inhibit")
        idle-inhibit toggle
        ;;
    "$power_profile")
        profile_menu
        ;;
    "$full_charge")
        # sudo rule in hosts/malevich/power.nix
        if power full >/dev/null 2>&1; then
            notify "Full charge" "Charging to 100% once; the limits return on unplug"
        else
            notify "Full charge" "failed (sudo rule?)"
        fi
        ;;
    "$log_out")
        #swaymsg exit
        loginctl terminate-session "${XDG_SESSION_ID-}"
        ;;
esac
