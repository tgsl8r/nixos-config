# fzf front end for quickget/quickemu; every VM lives in $VMS_DIR (default ~/vms).
# `vm` opens the picker; `vm help` lists the subcommands the picker binds to.

VMS_DIR="${VMS_DIR:-$HOME/vms}"
self="$0"

mkdir -p "$VMS_DIR"
# quickget writes paths relative to here, so quickemu must run from here too
cd "$VMS_DIR"
shopt -s nullglob

usage() {
	cat <<EOF
Usage: vm [command] [name]

  (none)            fzf picker over VMs in $VMS_DIR
  list              VMs and their state
  start <name>      boot with remote-viewer (SPICE), or reopen it if running
  stop <name>       ACPI power-off (graceful)
  kill <name>       force-kill
  snapshot <name>   create/apply/delete qcow2 snapshots (VM must be stopped)
  new               pick an OS from quickget and download it
  delete <name>     delete the VM's config and directory

Picker keys: enter start/view, ctrl-o stop, ctrl-k kill, ctrl-s snapshot,
             ctrl-n new, ctrl-x delete, ctrl-r refresh
EOF
}

die() {
	echo "vm: $*" >&2
	exit 1
}

pause() {
	read -rp "Press Enter to continue " _ || true
}

confirm() {
	local reply
	read -rp "$1 [y/N] " reply || return 1
	[[ $reply == [yY] ]]
}

# Value of key="value" from a quickget .conf
conf_get() {
	sed -n "s/^$2=\"\{0,1\}\([^\"]*\)\"\{0,1\}\$/\1/p" "$1.conf" | head -n 1
}

need_vm() {
	[[ -n ${1:-} ]] || die "missing VM name"
	[[ -f "$1.conf" ]] || die "no VM '$1' in $VMS_DIR"
}

disk() {
	local d
	d=$(conf_get "$1" disk_img)
	echo "${d:-$1/disk.qcow2}"
}

vmdir() {
	dirname "$(disk "$1")"
}

running() {
	local pidf
	pidf="$(vmdir "$1")/$1.pid"
	[[ -r $pidf ]] && kill -0 "$(head -n 1 "$pidf")" 2>/dev/null
}

cmd_list() {
	local conf name state
	for conf in *.conf; do
		name=${conf%.conf}
		if running "$name"; then state="● running"; else state="○ stopped"; fi
		printf '%s\t%s\t%s\n' "$name" "$state" "$(conf_get "$name" guest_os)"
	done
}

snapshots() {
	local d
	d=$(disk "$1")
	[[ -f $d ]] || return 0
	# -U: read even while QEMU holds the image lock
	qemu-img snapshot -l -U "$d" 2>/dev/null | awk 'NR > 2 { print $2 }'
}

cmd_preview() {
	need_vm "$1"
	local name=$1 dir d ports snaps tag
	dir=$(vmdir "$name")
	d=$(disk "$name")

	if running "$name"; then
		echo "● running (pid $(head -n 1 "$dir/$name.pid"))"
	else
		echo "○ stopped"
	fi
	echo
	echo "os:    $(conf_get "$name" guest_os)"
	echo "cpus:  $(conf_get "$name" cpu_cores)"
	echo "ram:   $(conf_get "$name" ram)"
	if [[ -f $d ]]; then
		echo "disk:  $(du -h "$d" | cut -f 1) used, $d"
	else
		echo "disk:  not created yet (first start creates it)"
	fi

	ports="$dir/$name.ports"
	if running "$name" && [[ -s $ports ]]; then
		echo
		while IFS=, read -r kind port _; do
			case $kind in
			ssh) echo "ssh:   ssh -p $port <user>@localhost" ;;
			spice) echo "spice: localhost:$port" ;;
			esac
		done <"$ports"
	fi

	snaps=$(snapshots "$name")
	if [[ -n $snaps ]]; then
		echo
		echo "snapshots:"
		while read -r tag; do echo "  $tag"; done <<<"$snaps"
	fi
}

cmd_start() {
	need_vm "$1"
	# Own session, so closing this terminal doesn't SIGHUP QEMU or the viewer
	if ! setsid -w quickemu --vm "$1.conf" --display spice --viewer remote-viewer; then
		pause
		return 1
	fi
}

cmd_stop() {
	need_vm "$1"
	running "$1" || die "$1 is not running"
	local sock
	sock="$(vmdir "$1")/$1-monitor.socket"
	[[ -S $sock ]] || die "no monitor socket at $sock"
	echo system_powerdown | socat - "unix-connect:$sock" >/dev/null
	echo "Sent ACPI power-off to $1"
}

cmd_kill() {
	need_vm "$1"
	running "$1" || die "$1 is not running"
	confirm "Force-kill $1? Unsaved guest data is lost." || return 0
	quickemu --vm "$1.conf" --kill
}

cmd_snapshot() {
	need_vm "$1"
	local name=$1 action tag
	if running "$name"; then
		echo "Stop $name before changing snapshots."
		pause
		return 1
	fi
	[[ -f $(disk "$name") ]] || die "$name has no disk yet"

	action=$(printf '%s\n' create apply delete | fzf --prompt "snapshot $name> " --height 6 --reverse) || return 0
	case $action in
	create)
		read -rp "New snapshot tag: " tag || return 0
		[[ -n $tag ]] || return 0
		;;
	apply | delete)
		tag=$(snapshots "$name" | fzf --prompt "$action> " --height 12 --reverse) || return 0
		if [[ $action == apply ]]; then
			confirm "Revert $name to '$tag'? Changes since then are lost." || return 0
		fi
		;;
	esac
	quickemu --vm "$name.conf" --snapshot "$action" "$tag"
	pause
}

cmd_new() {
	local pick os release edition
	# columns: os, release, edition, display name
	pick=$(quickget --list-csv | awk -F, 'NR > 1 { print $2 "\t" $3 "\t" $4 "\t" $1 }' |
		fzf --delimiter '\t' --prompt "new VM> " --header "os  release  edition  name" --reverse) || return 0
	IFS=$'\t' read -r os release edition _ <<<"$pick"
	quickget "$os" "$release" ${edition:+"$edition"} || true
	pause
}

cmd_delete() {
	need_vm "$1"
	local reply
	if running "$1"; then
		echo "Stop $1 before deleting it."
		pause
		return 1
	fi
	read -rp "Delete $1 and $(vmdir "$1")/ permanently? Type the name to confirm: " reply || return 0
	if [[ $reply != "$1" ]]; then
		echo "Not deleted."
		pause
		return 0
	fi
	quickemu --vm "$1.conf" --delete-vm
	pause
}

cmd_ui() {
	cmd_list | fzf \
		--delimiter '\t' \
		--reverse \
		--prompt "vm> " \
		--header "enter start/view · ^o stop · ^k kill · ^s snapshot · ^n new · ^x delete · ^r refresh" \
		--preview "$self _preview {1}" \
		--preview-window 'right,50%' \
		--bind "enter:execute($self start {1})+reload($self list)" \
		--bind "ctrl-o:execute-silent($self stop {1})+reload($self list)" \
		--bind "ctrl-k:execute($self kill {1})+reload($self list)" \
		--bind "ctrl-s:execute($self snapshot {1})+reload($self list)" \
		--bind "ctrl-n:execute($self new)+reload($self list)" \
		--bind "ctrl-x:execute($self delete {1})+reload($self list)" \
		--bind "ctrl-r:reload($self list)" ||
		true
}

case "${1:-}" in
"") cmd_ui ;;
list) cmd_list ;;
_preview) cmd_preview "${2:-}" ;;
start) cmd_start "${2:-}" ;;
stop) cmd_stop "${2:-}" ;;
kill) cmd_kill "${2:-}" ;;
snapshot) cmd_snapshot "${2:-}" ;;
new) cmd_new ;;
delete) cmd_delete "${2:-}" ;;
help | -h | --help) usage ;;
*)
	usage >&2
	exit 1
	;;
esac
