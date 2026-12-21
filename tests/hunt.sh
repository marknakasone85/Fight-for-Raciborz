#!/bin/zsh
# A computer player plays the three stages of the first monster hunt, all at once and faster than real
# time. Must say ALL GOOD three times.     tests/hunt.sh [--chatty] [--clock] [--seed=2]      one stage: ONLY=2 tests/hunt.sh
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
G=(25 40 60 80)
for s in ${=ONLY:-1 2 3}; do
  tests/game.pl ${LIMIT:-110} --headless --fixed-fps 60 --path . -- --test=play_hunt --level=hunt --stage=$s --gold=20 "$@" > "$OUT/h_$s.log" 2>&1 &
done
wait
for s in ${=ONLY:-1 2 3}; do echo "--- stage $s"; grep -E "^(ok  |BAD |RESULT|     )|SCRIPT ERROR|res://|out of time" "$OUT/h_$s.log" | tail -${LINES_:-14}; done
