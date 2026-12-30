#!/usr/bin/env bash
# Save the TV's current state. Read-only: changes nothing on the TV.
# Usage: scripts/backup.sh <tv-ip:port> [--apks]
set -euo pipefail

TV="${1:?usage: backup.sh <tv-ip:port> [--apks]}"
OUT="$(cd "$(dirname "$0")/.." && pwd)/backups/$(date +%Y-%m-%d_%H%M%S)"
tv() { adb -s "$TV" shell "$@" </dev/null | tr -d '\r'; }
# Names come from the TV, so check them before using them in paths or commands.
PKG_RE='^[A-Za-z][A-Za-z0-9_]*([.][A-Za-z0-9_]+)*$'
HOME_RE='^[A-Za-z0-9_.]+/[A-Za-z0-9_.$]+$'

[ "$(adb -s "$TV" get-state 2>/dev/null)" = "device" ] || {
  echo "TV not connected at $TV. Run: adb connect $TV, then accept the prompt on the TV." >&2; exit 1; }
mkdir -p "$OUT"

tv getprop > "$OUT/getprop.txt"
tv pm list packages --user 0 -f > "$OUT/packages-all.txt"
tv pm list packages --user 0 -s | sort > "$OUT/packages-system.txt"
tv pm list packages --user 0 -3 | sort > "$OUT/packages-user.txt"
tv pm list packages --user 0 -d | sort > "$OUT/packages-disabled.txt"
for ns in system secure global; do tv settings list "$ns" > "$OUT/settings-$ns.txt"; done
tv cmd package resolve-activity --brief -a android.intent.action.MAIN \
  -c android.intent.category.HOME | tail -1 > "$OUT/home-activity.txt"
tv dumpsys meminfo > "$OUT/meminfo.txt"
tv df -h > "$OUT/storage.txt" || true
tv ps -A > "$OUT/processes.txt" || true
adb -s "$TV" exec-out screencap -p </dev/null > "$OUT/screen.png" || true

# An empty core file means the backup is useless, so fail loudly.
for f in getprop packages-all settings-global home-activity; do
  [ -s "$OUT/$f.txt" ] || { echo "BACKUP INCOMPLETE: $f.txt is empty" >&2; exit 1; }
done
[[ "$(cat "$OUT/home-activity.txt")" =~ $HOME_RE ]] || {
  echo "BACKUP INCOMPLETE: could not identify the current home screen" >&2; exit 1; }

if [ "${2:-}" = "--apks" ]; then
  mkdir -p "$OUT/apks"
  failed=0
  while IFS= read -r pkg; do
    [[ "$pkg" =~ $PKG_RE ]] || { echo "skipping invalid package name" >&2; failed=$((failed + 1)); continue; }
    for path in $(tv pm path "$pkg" | sed 's/^package://'); do
      [[ "$path" =~ ^/.*\.apk$ ]] || { echo "skipping unexpected path for $pkg" >&2; failed=$((failed + 1)); continue; }
      mkdir -p "$OUT/apks/$pkg"
      adb -s "$TV" pull "$path" "$OUT/apks/$pkg/$(basename "$path")" </dev/null >/dev/null 2>&1 || {
        echo "could not copy $path" >&2; failed=$((failed + 1)); }
    done
  done < <(cat "$OUT/packages-system.txt" "$OUT/packages-user.txt" | sed 's/^package://')
  echo "App files that could not be copied: $failed"
fi

echo "Saved $(wc -l < "$OUT/packages-all.txt" | tr -d ' ') packages to $OUT"
