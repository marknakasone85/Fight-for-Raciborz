#!/bin/zsh
# A computer player plays the four stages of the Fall (phase 0, today's town at war), all at once and faster than real
# time. Must say ALL GOOD four times.     tests/fall.sh [--chatty] [--clock] [--seed=2]      one stage: ONLY=3 tests/fall.sh
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
G=(25 40 60 80)
for s in ${=ONLY:-1 2 3 4}; do
  tests/game.pl ${LIMIT:-110} --headless --fixed-fps 60 --path . -- --test=play2027 --year=2027 --stage=$s --gold=$G[$s] "$@" > "$OUT/f_$s.log" 2>&1 &
done
wait
for s in ${=ONLY:-1 2 3 4}; do echo "--- stage $s"; grep -E "^(ok  |BAD |RESULT|     )|SCRIPT ERROR|res://|out of time" "$OUT/f_$s.log" | tail -${LINES_:-14}; done
