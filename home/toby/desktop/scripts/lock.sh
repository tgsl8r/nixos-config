# lock: lock the session with waylock. Extra arguments are passed to waylock
# (e.g. -fork-on-lock to return once locked, for suspend or swayidle).

# Optional: -input-alt-color 0x1d2021
waylock \
  -ignore-empty-password \
  -init-color 0x1d2021 \
  -input-color 0x5a524c \
  -fail-color 0xea6962 \
  "$@" \
  > /dev/null 2>&1

