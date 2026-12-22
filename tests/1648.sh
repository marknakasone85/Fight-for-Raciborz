#!/bin/zsh
# A computer player plays the three stages of 1648 (level_1648.gd), all at once and faster than real time.
# Must say ALL GOOD three times.     tests/1648.sh [--chatty] [--clock] [--seed=2]      one stage: ONLY=2 tests/1648.sh
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
for s in ${=ONLY:-1 2 3}; do
  tests/game.pl ${LIMIT:-150} --headless --fixed-fps 60 --path . -- --test=play_1648 --level=1648 --stage=$s --gold=120 "$@" > "$OUT/p48_$s.log" 2>&1 &
done
wait
for s in ${=ONLY:-1 2 3}; do echo "--- stage $s"; grep -E "^(ok  |BAD |RESULT|     )|SCRIPT ERROR|res://|out of time" "$OUT/p48_$s.log" | tail -${LINES_:-16}; done
