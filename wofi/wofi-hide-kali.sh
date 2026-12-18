#!/usr/bin/env bash

# check proses
if pgrep -x wofi >/dev/null; then
  pkill -x wofi
  exit 0
fi

# set path
FILTERED="$HOME/.cache/wofi-filtered"
MARKER="$FILTERED/.built"

# parameter
[[ $1 == "-kill" ]] && [ -d "$FILTERED/" ] && [ -z "$2" ] && rm -rf  "$FILTERED/" && echo "[-] $FILTERED/" && exit

# rebuild cuma kalau belum pernah, atau ada app baru/hilang
if [[ ! -f "$MARKER" ]] \
   || [[ /usr/share/applications -nt "$MARKER" ]] \
   || [[ /usr/local/share/applications -nt "$MARKER" ]]; then

  mkdir -p "$FILTERED/applications"

  for d in icons pixmaps mime glycin-loaders; do
    ln -sfn "/usr/share/$d" "$FILTERED/$d"
  done

  find "$FILTERED/applications" -type l -delete

  for f in /usr/share/applications/*.desktop /usr/local/share/applications/*.desktop; do
    [ -e "$f" ] || continue
    base=$(basename "$f")

    [[ "$base" == kali-* ]] && continue
    grep -qi "^Categories=.*kali" "$f" && continue

    ln -sfn "$f" "$FILTERED/applications/$base"
  done

  touch "$MARKER"
fi

XDG_DATA_DIRS="$FILTERED:/usr/local/share" wofi --show drun
