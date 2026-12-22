#!/bin/bash
# Opens a LÖVE game for testing without getting in anyone's way: no focus, no sound, and QUIET=1 so that the game neither
# reads nor writes the player's saved settings.   tools/quiet.sh DIR [arguments of the game]
# What the game printed comes when it closes. Stopping this script closes the game too.
dir=$(cd "$1" && pwd) || exit 1
shift
if [ ! -d /Applications/love.app ]; then # shortcut: silent, but the window may take the focus; run it under xvfb-run there
  exec env QUIET=1 ALSOFT_DRIVERS=null love "$dir" "$@"
fi
out=$(mktemp -d)
game="$out/quiet-$(basename "$dir").love" # packed, as macOS asks whether LÖVE may read folders like Downloads
finish() {
  pids=$(lsof -a -t -c love "$out/out" 2>/dev/null) && kill $pids
  wait
  cat "$out/out"
  cat "$out/err" >&2
  rm -r "$out"
}
trap finish EXIT
trap 'exit 1' INT TERM HUP ALRM
touch "$out/out" "$out/err"
(cd "$dir" && zip -qr0 "$game" . -x ".git/*" "concept/*") || exit 1
# started directly instead of with open -g, love.app comes to the front for a moment whatever SDL is told
open -g -n -W -a /Applications/love.app --env QUIET=1 --env SDL_MAC_BACKGROUND_APP=1 --env ALSOFT_DRIVERS=null \
  --stdout "$out/out" --stderr "$out/err" --args "$game" "$@" &
# a killed parent (just, a time limit) sends nothing on, so watch for it
while kill -0 $! 2>/dev/null && kill -0 $PPID 2>/dev/null; do sleep 0.3; done
