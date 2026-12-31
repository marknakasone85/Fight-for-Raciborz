#!/bin/zsh
# A computer player plays the four stages of 2032, the last pocket (phase 9), all at once and faster than real
# time. Must say ALL GOOD four times.     tests/pocket.sh [--chatty] [--clock] [--seed=2]      one stage: ONLY=2 tests/pocket.sh
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
G=(25 40 60 80)
for s in ${=ONLY:-1 2 3 4}; do
  tests/game.pl ${LIMIT:-220} --headless --fixed-fps 60 --path . -- --test=play_pocket --level=pocket --stage=$s --gold=20 "$@" > "$OUT/p_$s.log" 2>&1 &
done
wait
for s in ${=ONLY:-1 2 3 4}; do echo "--- stage $s"; grep -E "^(ok  |BAD |RESULT|     )|SCRIPT ERROR|res://|out of time" "$OUT/p_$s.log" | tail -${LINES_:-14}; done
