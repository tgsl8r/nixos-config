# ff-backup: back up and restore Firefox's open windows/tabs (session store) on Linux.

PROG=${0##*/}

usage() {
  cat <<EOF
Usage:
  $PROG backup  [-p PROFILE] [DEST_DIR]
  $PROG restore [-p PROFILE] [-f] [DEST_DIR | ARCHIVE]
  $PROG profiles

profiles Lists Firefox profiles (names and paths); the default is marked *.
backup  Saves the session to DEST_DIR (default: current directory) as
         firefox-session-YYYYmmdd-HHMMSS.tar.gz
restore  Restores from ARCHIVE, or the newest firefox-session-*.tar.gz in
         DEST_DIR (default: current directory). Firefox must be closed.

Options:
  -p PROFILE  Profile name (as in about:profiles) or path to a profile dir.
              Default: the profile Firefox launches by default.
  -f          Restore even if Firefox appears to be running.
  -h          Show this help.

Supports native, Flatpak and Snap installs.
EOF
}

die() { echo "$PROG: $*" >&2; exit 1; }

# --- locate the Firefox config root -----------------------------------------
find_root() {
  local r
  for r in \
    "$HOME/.mozilla/firefox" \
    "$HOME/.config/mozilla/firefox" \
    "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
    "$HOME/snap/firefox/common/.mozilla/firefox"; do
    if [[ -f $r/profiles.ini ]]; then
      printf '%s\n' "$r"
      return 0
    fi
  done
  return 1
}

# --- resolve a profile directory --------------------------------------------
# $1 = root, $2 = requested profile (may be empty)
find_profile() {
  local root=$1 want=${2:-} out=""

  if [[ -n $want && -d $want ]]; then
    printf '%s\n' "$(cd "$want" && pwd)"
    return 0
  fi

  out=$(awk -v root="$root" -v want="$want" '
    function flush() {
      if (sec ~ /^\[Profile/ && path != "") {
        full = (rel == "0") ? path : root "/" path
        if (isdef) def = full
        if (want != "" && (name == want || path == want) && match_ == "") match_ = full
      }
      path = ""; rel = "1"; name = ""; isdef = 0
    }
    BEGIN { FS = "="; rel = "1" }
    /^\[/ { flush(); sec = $0; next }
    {
      k = $1; v = substr($0, index($0, "=") + 1); sub(/\r$/, "", v)
      if (sec ~ /^\[Install/ && k == "Default") inst = v
      if (sec ~ /^\[Profile/) {
        if (k == "Path") path = v
        else if (k == "IsRelative") rel = v
        else if (k == "Name") name = v
        else if (k == "Default" && v == "1") isdef = 1
      }
    }
    END {
      flush()
      if (want != "") { if (match_ != "") print match_ }
      else if (inst != "") print root "/" inst
      else if (def != "") print def
    }' "$root/profiles.ini")

  if [[ -z $out && -z $want ]]; then
    local c
    for c in "$root"/*.default-release "$root"/*.default; do
      [[ -d $c ]] && { out=$c; break; }
    done
  fi

  [[ -n $out && -d $out ]] || die "could not find Firefox profile${want:+ '$want'} under $root"
  printf '%s\n' "$out"
}

list_profiles() {
  local root=$1 def="" name path
  def=$(find_profile "$root" "" 2>/dev/null) || def=""
  echo "Firefox config: $root"
  awk -v root="$root" '
    function flush() {
      if (sec ~ /^\[Profile/ && path != "")
        print name "\t" ((rel == "0") ? path : root "/" path)
      path = ""; rel = "1"; name = ""
    }
    BEGIN { FS = "="; rel = "1" }
    /^\[/ { flush(); sec = $0; next }
    {
      k = $1; v = substr($0, index($0, "=") + 1); sub(/\r$/, "", v)
      if (sec ~ /^\[Profile/) {
        if (k == "Path") path = v
        else if (k == "IsRelative") rel = v
        else if (k == "Name") name = v
      }
    }
    END { flush() }' "$root/profiles.ini" |
  while IFS=$'\t' read -r name path; do
    if [[ $path == "$def" ]]; then
      printf '* %-20s %s  (default)\n' "$name" "$path"
    else
      printf '  %-20s %s\n' "$name" "$path"
    fi
  done
}

firefox_running() { pgrep -x 'firefox|firefox-bin|firefox-esr' >/dev/null 2>&1; }

# --- argument parsing --------------------------------------------------------
[[ $# -ge 1 ]] || { usage >&2; exit 1; }
cmd=$1; shift
case $cmd in
  backup|restore) ;;
  profiles|list)
    root=$(find_root) || die "no Firefox profiles.ini found (looked in native, Flatpak and Snap locations)"
    list_profiles "$root"
    exit 0 ;;
  -h|--help|help) usage; exit 0 ;;
  *) usage >&2; exit 1 ;;
esac

profile_arg="" force=0 target=""
while [[ $# -gt 0 ]]; do
  case $1 in
    -p) [[ $# -ge 2 ]] || die "-p needs a value"; profile_arg=$2; shift 2 ;;
    -f) force=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; target=${1:-}; break ;;
    -*) die "unknown option: $1" ;;
    *) [[ -z $target ]] || die "too many arguments"; target=$1; shift ;;
  esac
done

root=$(find_root) || die "no Firefox profiles.ini found (looked in native, Flatpak and Snap locations)"
profile=$(find_profile "$root" "$profile_arg")

# --- backup ------------------------------------------------------------------
if [[ $cmd == backup ]]; then
  dest=${target:-$PWD}
  mkdir -p "$dest"

  items=()
  if [[ -e $profile/sessionstore.jsonlz4 ]]; then items+=(sessionstore.jsonlz4); fi
  if [[ -d $profile/sessionstore-backups ]]; then items+=(sessionstore-backups); fi
  [[ ${#items[@]} -gt 0 ]] || die "no session files found in $profile"

  out="$dest/firefox-session-$(date +%Y%m%d-%H%M%S).tar.gz"
  tar -czf "$out" -C "$profile" "${items[@]}"
  echo "Backed up session from $profile"
  echo "  -> $out"
  exit 0
fi

# --- restore -----------------------------------------------------------------
if firefox_running && [[ $force -eq 0 ]]; then
  die "Firefox is running; close it first (it would overwrite the restored session on exit), or use -f"
fi

src=${target:-$PWD}
if [[ -f $src ]]; then
  archive=$src
elif [[ -d $src ]]; then
  archive=""
  for f in "$src"/firefox-session-*.tar.gz; do   # glob sorts by timestamp; last is newest
    [[ -f $f ]] && archive=$f
  done
  [[ -n $archive ]] || die "no firefox-session-*.tar.gz in $src"
else
  die "not found: $src"
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tar -xzf "$archive" -C "$tmp" --no-same-owner
[[ -e $tmp/sessionstore.jsonlz4 || -d $tmp/sessionstore-backups ]] \
  || die "$archive does not look like a Firefox session backup"

stamp=$(date +%Y%m%d-%H%M%S)
for item in sessionstore.jsonlz4 sessionstore-backups; do
  if [[ -e $profile/$item ]]; then
    mv "$profile/$item" "$profile/$item.pre-restore-$stamp"
  fi
  if [[ -e $tmp/$item ]]; then
    mv "$tmp/$item" "$profile/$item"
  fi
done

echo "Restored $archive"
echo "  -> $profile"
echo "Previous session files were kept as *.pre-restore-$stamp in that profile."
echo "Start Firefox; if it doesn't reopen your tabs, use History > Restore Previous Session."
