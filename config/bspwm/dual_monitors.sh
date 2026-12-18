#!/bin/sh
# Configure BSPWM desktops without forcing fixed 1080p/1440p modes.
# Monitor names and supported modes vary across AMD GPUs, docks and laptops.

set -eu

CONNECTED_MONITORS=$(xrandr --query | awk '$2 == "connected" { print $1 }')
[ -n "$CONNECTED_MONITORS" ] || {
  echo "bspwm: no connected X11 monitor detected; keeping default desktops." >&2
  exit 0
}

INTERNAL_MONITOR=$(printf '%s\n' "$CONNECTED_MONITORS" | grep -E '^(eDP|LVDS)' | head -n 1 || true)
if [ -z "$INTERNAL_MONITOR" ]; then
  INTERNAL_MONITOR=$(printf '%s\n' "$CONNECTED_MONITORS" | head -n 1)
fi

EXTERNAL_MONITOR=$(printf '%s\n' "$CONNECTED_MONITORS" | grep -Fvx "$INTERNAL_MONITOR" | head -n 1 || true)

if [ -n "$EXTERNAL_MONITOR" ]; then
  # Five workspaces on the external display, four on the internal display.
  bspc monitor "$EXTERNAL_MONITOR" -d 1 2 3 4 5
  bspc monitor "$INTERNAL_MONITOR" -d 6 7 8 9
  bspc wm -O "$EXTERNAL_MONITOR" "$INTERNAL_MONITOR"
else
  bspc monitor "$INTERNAL_MONITOR" -d 1 2 3 4 5 6 7 8 9
fi
