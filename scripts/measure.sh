#!/usr/bin/env bash
# Time how fast the TV is, so before/after optimisation can be compared.
# Changes nothing except closing apps it times, and rebooting if --boot is given.
# Usage: scripts/measure.sh <tv-ip:port> <label> [--boot]
#   label: e.g. before, after-batch1, after-launcher
set -euo pipefail

TV="${1:?usage: measure.sh <tv-ip:port> <label> [--boot]}"
LABEL="${2:?usage: measure.sh <tv-ip:port> <label> [--boot]}"
[[ "$LABEL" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "label: letters, digits, - and _ only" >&2; exit 1; }
RUNS=3
OUT="$(cd "$(dirname "$0")/.." && pwd)/measurements"
CSV="$OUT/$(date +%Y-%m-%d_%H%M%S)_$LABEL.csv"
tv() { adb -s "$TV" shell "$@" </dev/null | tr -d '\r'; }
PKG_RE='^[A-Za-z][A-Za-z0-9_]*([.][A-Za-z0-9_]+)*$'
ACT_RE='^[A-Za-z0-9_.]+/[A-Za-z0-9_.$]+$'
# Apps to time if installed: Settings, YouTube, Play Store, Netflix, Prime Video, Hotstar.
APPS="com.android.tv.settings com.google.android.youtube.tv com.android.vending
com.netflix.ninja com.amazon.amazonvideo.livingroom in.startv.hotstar"

[ "$(adb -s "$TV" get-state 2>/dev/null)" = "device" ] || { echo "TV not connected at $TV" >&2; exit 1; }
mkdir -p "$OUT"
echo "metric,value,unit" > "$CSV"
row() { echo "$1,$2,$3" >> "$CSV"; printf '%-40s %s %s\n' "$1" "$2" "$3"; }
median() { sort -n | awk '{a[NR]=$1} END {print (NR ? a[int((NR+1)/2)] : "")}'; }

if [ "${3:-}" = "--boot" ]; then
  echo "Rebooting to time start-up..."
  start=$(date +%s)
  adb -s "$TV" reboot </dev/null
  sleep 15
  # Over Wi-Fi the TV drops off the network while rebooting, so keep reconnecting.
  until adb connect "$TV" >/dev/null 2>&1 && [ "$(tv getprop sys.boot_completed 2>/dev/null)" = "1" ]; do
    [ $(( $(date +%s) - start )) -lt 300 ] || { echo "TV did not come back within 5 minutes" >&2; exit 1; }
    sleep 2
  done
  row boot_to_completed_s $(( $(date +%s) - start )) s
  sleep 30  # let start-up apps settle before measuring memory
fi

# Memory, processes, storage
mem() { tv cat /proc/meminfo | awk -v k="$1:" '$1==k {print int($2/1024)}'; }
row ram_total "$(mem MemTotal)" MB
row ram_available "$(mem MemAvailable)" MB
row swap_used $(( $(mem SwapTotal) - $(mem SwapFree) )) MB
row processes "$(tv ps -A | tail -n +2 | wc -l | tr -d ' ')" count
row data_free "$(tv df -k /data | awk 'NR==2 {print int($4/1024)}')" MB
row packages_enabled "$(tv pm list packages --user 0 -e | wc -l | tr -d ' ')" count

# App cold starts: close the app, open it, read Android's own start-up time.
cold_start() {  # name activity
  local name="$1" act="$2" pkg="${2%%/*}" times=() t
  for _ in $(seq "$RUNS"); do
    tv am force-stop "$pkg" >/dev/null; sleep 2
    t="$(tv am start -W -n "$act" | awk -F': ' '/TotalTime/ {print $2}')"
    [ -n "$t" ] && times+=("$t")
    sleep 4; tv input keyevent KEYCODE_HOME >/dev/null; sleep 2
  done
  [ ${#times[@]} -gt 0 ] || { echo "could not time $name" >&2; return; }
  row "cold_start_$name" "$(printf '%s\n' "${times[@]}" | median)" ms
}

home="$(tv cmd package resolve-activity --brief -a android.intent.action.MAIN \
  -c android.intent.category.HOME | tail -1)"
[[ "$home" =~ $ACT_RE ]] && cold_start home "$home" || echo "could not identify home screen" >&2

for pkg in $APPS; do
  [[ "$pkg" =~ $PKG_RE ]] || continue
  tv pm list packages --user 0 -e "$pkg" | grep -qx "package:$pkg" || continue
  act="$(tv cmd package resolve-activity --brief -a android.intent.action.MAIN \
    -c android.intent.category.LEANBACK_LAUNCHER "$pkg" | tail -1)"
  [[ "$act" =~ $ACT_RE ]] || act="$(tv cmd package resolve-activity --brief -a android.intent.action.MAIN \
    -c android.intent.category.LAUNCHER "$pkg" | tail -1)"
  [[ "$act" =~ $ACT_RE ]] && cold_start "${pkg//./_}" "$act" || echo "no start screen for $pkg" >&2
done

echo "Saved to $CSV"
