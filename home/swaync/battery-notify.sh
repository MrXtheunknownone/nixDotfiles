#!/usr/bin/env bash
# Notifies once per downward threshold crossing. The state file holds the last
# threshold announced, so a slow drain does not reopen the same banner every minute.
set -u

BATTERY=${BATTERY_PATH:-/sys/class/power_supply/BAT0}
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/battery-notify.state"

LOW=20
CRITICAL=10
EMERGENCY=5
RESET_ABOVE=25

[ -r "$BATTERY/capacity" ] || exit 0

capacity=$(cat "$BATTERY/capacity")
status=$(cat "$BATTERY/status")

last_level=999
last_id=0
[ -r "$STATE_FILE" ] && read -r last_level last_id < "$STATE_FILE"
[ -n "$last_level" ] || last_level=999
[ -n "$last_id" ] || last_id=0

if [ "$status" = "Charging" ] || [ "$capacity" -gt "$RESET_ABOVE" ]; then
  printf '999 0\n' > "$STATE_FILE"
  exit 0
fi

level=999
for threshold in "$LOW" "$CRITICAL" "$EMERGENCY"; do
  [ "$capacity" -le "$threshold" ] && level=$threshold
done

[ "$level" -lt "$last_level" ] || exit 0

remaining=""
if [ -r "$BATTERY/energy_now" ] && [ -r "$BATTERY/power_now" ]; then
  energy=$(cat "$BATTERY/energy_now")
  power=$(cat "$BATTERY/power_now")
  if [ "$power" -gt 0 ]; then
    minutes=$((energy * 60 / power))
    remaining=$(printf '%dh %02dm left' $((minutes / 60)) $((minutes % 60)))
  fi
fi

case "$level" in
  "$EMERGENCY") urgency=critical; icon=battery-empty;   summary="BATTERY ${capacity}% — PLUG IN NOW" ;;
  "$CRITICAL")  urgency=critical; icon=battery-caution; summary="Battery critical — ${capacity}%" ;;
  *)            urgency=normal;   icon=battery-low;     summary="Battery low — ${capacity}%" ;;
esac

# -r 0 means "no replacement" to libnotify, so the first banner needs no special case.
id=$(notify-send -p -r "$last_id" -a "LCARS" -u "$urgency" -i "$icon" \
  "$summary" "${remaining:-On battery}")

# An empty id means the send failed (swaync not up yet after a cold boot); leave the
# threshold unannounced so the next tick retries instead of swallowing the warning.
[ -n "$id" ] && printf '%s %s\n' "$level" "$id" > "$STATE_FILE"
