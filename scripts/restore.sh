#!/usr/bin/env bash
# Re-enable everything disabled since a backup, and put the old home screen back.
# Usage: scripts/restore.sh <tv-ip:port> <backup-folder>
# Does not undo: installed apps, changed settings, or anything uninstalled.
set -euo pipefail

TV="${1:?usage: restore.sh <tv-ip:port> <backup-folder>}"
SRC="${2:?usage: restore.sh <tv-ip:port> <backup-folder>}"
tv() { adb -s "$TV" shell "$@" </dev/null | tr -d '\r'; }
# Backup files and TV output are data, so check names before sending them to the TV's shell.
PKG_RE='^[A-Za-z][A-Za-z0-9_]*([.][A-Za-z0-9_]+)*$'
HOME_RE='^[A-Za-z0-9_.]+/[A-Za-z0-9_.$]+$'

[ -f "$SRC/packages-disabled.txt" ] && [ -s "$SRC/home-activity.txt" ] || {
  echo "$SRC is not a complete backup" >&2; exit 1; }
[ "$(adb -s "$TV" get-state 2>/dev/null)" = "device" ] || { echo "TV not connected at $TV" >&2; exit 1; }

home="$(cat "$SRC/home-activity.txt")"
[[ "$home" =~ $HOME_RE ]] || { echo "Invalid home screen name in $SRC" >&2; exit 1; }

now="$(tv pm list packages --user 0 -d | sort)"
todo="$(comm -13 <(sort "$SRC/packages-disabled.txt") <(printf '%s\n' "$now") | sed 's/^package://' | sed '/^$/d')"

failed=0
for pkg in $todo; do
  [[ "$pkg" =~ $PKG_RE ]] || { echo "skipping invalid package name" >&2; failed=1; continue; }
  if tv pm enable --user 0 "$pkg" >/dev/null; then echo "enabled $pkg"
  else echo "FAILED $pkg" >&2; failed=1; fi
done
[ -n "$todo" ] || echo "Nothing to re-enable."

tv "cmd package set-home-activity '$home'"
exit "$failed"
