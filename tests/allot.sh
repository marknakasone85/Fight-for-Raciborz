#!/bin/zsh
# A computer player plays the two stages of Uncle's allotment (phase 0), all at once and faster than real
# time. Must say ALL GOOD twice.     tests/allot.sh [--chatty] [--clock] [--seed=2]      one stage: ONLY=2 tests/allot.sh
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
G=(25 40 60 80)
for s in ${=ONLY:-1 2}; do
  tests/game.pl ${LIMIT:-110} --headless --fixed-fps 60 --path . -- --test=play_allot --level=allotment --stage=$s --gold=20 "$@" > "$OUT/a_$s.log" 2>&1 &
done
wait
for s in ${=ONLY:-1 2}; do echo "--- stage $s"; grep -E "^(ok  |BAD |RESULT|     )|SCRIPT ERROR|res://|out of time" "$OUT/a_$s.log" | tail -${LINES_:-14}; done
