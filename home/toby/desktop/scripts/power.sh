# power: day-to-day power management for the ThinkPad T14s Gen 6 AMD (TLP + tlp-pd).

BAT=/sys/class/power_supply/BAT0
AC=/sys/class/power_supply/AC
CPU=/sys/devices/system/cpu
PANEL=$(ls -d /sys/class/drm/card*-eDP-*/amdgpu 2>/dev/null | head -1 || true)

die() {
    printf 'power: %s\n' "$*" >&2
    exit 1
}
need() { command -v "$1" >/dev/null || die "$1 not found (is TLP installed?)"; }
rd() { cat "$1" 2>/dev/null || echo "?"; }

usage() {
    cat <<'EOF'
Usage: power [command]

Status
  status            Power source, battery, draw, profile and tuning (default)
  watch [secs]      Live battery and power draw, refreshed every secs (default 2)
  stat              Full TLP report (sudo tlp-stat -s -p -b)
  top               powertop (sudo)

Profiles (via tlp-pd; no sudo)
  perf              Switch to performance
  bal               Switch to balanced
  save              Switch to power-saver
  auto              Return to automatic AC/battery switching (sudo tlp start)
  run CMD [ARGS]    Run CMD with a performance hold until it exits (tlpctl launch)

Battery charging (sudo)
  full              Charge to 100% once; the 75/80 limits come back on unplug
  limit [START STOP]
                    Restore the configured limits, or set START/STOP temporarily
EOF
}

watts() { # µW -> W
    local v
    v=$(rd "$1")
    [[ $v == "?" ]] && {
        echo "?"
        return
    }
    awk -v u="$v" 'BEGIN { printf "%.1f", u / 1000000 }'
}

time_left() {
    local now full pw st
    now=$(rd "$BAT/energy_now")
    full=$(rd "$BAT/energy_full")
    pw=$(rd "$BAT/power_now")
    st=$(rd "$BAT/status")
    [[ $pw == "?" || $pw -eq 0 ]] && {
        echo "-"
        return
    }
    case $st in
    Discharging) awk -v e="$now" -v p="$pw" 'BEGIN { h = e / p; printf "%dh%02dm left", h, (h - int(h)) * 60 }' ;;
    Charging) awk -v e="$now" -v f="$full" -v p="$pw" 'BEGIN { h = (f - e) / p; printf "%dh%02dm to full", h, (h - int(h)) * 60 }' ;;
    *) echo "-" ;;
    esac
}

status() {
    local src="battery" profile="?"
    [[ $(rd "$AC/online") == 1 ]] && src="AC"
    command -v tlpctl >/dev/null && profile=$(tlpctl get 2>/dev/null || echo "?")

    printf '%-16s %s\n' \
        "Source" "$src" \
        "Battery" "$(rd "$BAT/capacity")% ($(rd "$BAT/status"), $(time_left))" \
        "Draw" "$(watts "$BAT/power_now") W" \
        "Health" "$(awk -v f="$(rd "$BAT/energy_full")" -v d="$(rd "$BAT/energy_full_design")" 'BEGIN { printf "%.0f%% of design", f / d * 100 }' 2>/dev/null), $(rd "$BAT/cycle_count") cycles" \
        "Charge limits" "start $(rd "$BAT/charge_control_start_threshold")% / stop $(rd "$BAT/charge_control_end_threshold")%" \
        "TLP profile" "$profile" \
        "Platform" "$(rd /sys/firmware/acpi/platform_profile)" \
        "Governor/EPP" "$(rd "$CPU/cpu0/cpufreq/scaling_governor") / $(rd "$CPU/cpu0/cpufreq/energy_performance_preference")" \
        "CPU boost" "$(rd "$CPU/cpufreq/boost")" \
        "Panel ABM" "$([[ -n $PANEL ]] && rd "$PANEL/panel_power_savings" || echo "?")"
}

watch_power() {
    local secs=${1:-2}
    while :; do
        printf '\r%s  %3s%%  %6s W  %-18s' "$(date +%T)" "$(rd "$BAT/capacity")" \
            "$(watts "$BAT/power_now")" "$(time_left)"
        sleep "$secs"
    done
}

set_profile() {
    need tlpctl
    tlpctl set "$1"
    status
}

cmd=${1:-status}
shift || true
case $cmd in
status | s) status ;;
watch | w) watch_power "$@" ;;
stat)
    need tlp-stat
    sudo tlp-stat -s -p -b
    ;;
top)
    need powertop
    sudo powertop
    ;;
perf | performance) set_profile performance ;;
bal | balanced) set_profile balanced ;;
save | saver | power-saver) set_profile power-saver ;;
auto)
    need tlp
    sudo tlp start
    status
    ;;
run)
    need tlpctl
    [[ $# -gt 0 ]] || die "run needs a command"
    exec tlpctl launch "$@"
    ;;
full | fullcharge)
    need tlp
    sudo tlp fullcharge BAT0
    ;;
limit)
    need tlp
    if [[ $# -eq 0 ]]; then
        sudo tlp setcharge BAT0
    elif [[ $# -eq 2 ]]; then
        sudo tlp setcharge "$1" "$2" BAT0
    else die "limit takes no arguments or START STOP"; fi
    ;;
help | -h | --help) usage ;;
*)
    usage >&2
    exit 2
    ;;
esac
