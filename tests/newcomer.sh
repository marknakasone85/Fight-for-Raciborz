#!/bin/zsh
# Somebody who's never played it, in every level, from the first screen (tests/newcomer.gd). Not pass or fail: it says where they were lost, stuck or slow.
#   tests/newcomer.sh [levels]      LIMIT=100 (seconds of yours for each), AT_ONCE=4, SECS=900 (seconds of the game's)
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; n=0
L=("$@"); (( $#L )) || L=(fall allotment 1241 1648 maze 1683 1794 haiti 1920 1921 1943 1945 1981 1983 pocket hunt)
for l in $L; do
  rm -f "$HOME/Library/Application Support/Godot/app_userdata/The Fight for Racibórz/profile_new$l.json"
  tests/game.pl ${LIMIT:-100} --headless --fixed-fps 60 --path . -s tests/newcomer.gd -- --profile=new$l --play=$l --secs=${SECS:-900} ${=FLAGS_} > "$OUT/n_$l.log" 2>&1 &
  n=$((n+1)); [ $((n % ${AT_ONCE:-4})) = 0 ] && wait
done; wait
for l in $L; do echo "=== $l"; grep -E "^PLAYING|^FINISHED|^ENOUGH|---|STUCK|SHUT IN|things to eat|bumping|LOST|I.m at|NO USE|SLOW|TAB|NO PROMPT|SCRIPT ERROR|res://|out of time" "$OUT/n_$l.log" | awk '{k=$0; sub(/^ *[0-9]+ s/,"",k); if (c[k]++<2) print}' | cut -c1-190 | tail -${LINES_:-22}; done
