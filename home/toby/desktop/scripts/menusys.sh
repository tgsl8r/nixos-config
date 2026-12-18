
#### Options ###
power_off=" Shutdown"
reboot="󰜉 Reboot"
lock_screen=" Lock Screen"
suspend=" Suspend"
hibernate="󰒲 Hibernate"
log_out="󰍃 Log Out"
if [ "$(idle-inhibit status)" = on ]; then
    idle_inhibit="󰅶 Idle Inhibit: on"
else
    idle_inhibit="󰾪 Idle Inhibit: off"
fi

# Options passed to fuzzel
options="$power_off\n$reboot\n$suspend\n$hibernate\n$log_out\n$lock_screen\n$idle_inhibit"
lines="$(echo "$options" | grep -oF '\n' | wc -l)"
rofi_command="fuzzel -d -w 14 -l $((lines+1))"
chosen="$(printf "$options" | $rofi_command )"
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
    "$log_out")
        #swaymsg exit
        loginctl terminate-session "${XDG_SESSION_ID-}"
        ;;
esac
