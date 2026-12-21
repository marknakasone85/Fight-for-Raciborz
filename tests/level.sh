#!/bin/zsh
# A computer player plays the four stages of 1241, all at the same time and faster than real time (about 45 s).
# Must say ALL GOOD four times.     tests/level.sh [--chatty] [--clock] [--seed=2]      one stage: ONLY=3 tests/level.sh
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
G=(40 60 80 90)
for s in ${=ONLY:-1 2 3 4}; do
  tests/game.pl ${LIMIT:-75} --headless --fixed-fps 60 --path . -- --test=play1241 --year=1241 --stage=$s --gold=$G[$s] "$@" > "$OUT/l_$s.log" 2>&1 &
done
wait
for s in ${=ONLY:-1 2 3 4}; do echo "--- stage $s"; grep -E "^(ok  |BAD |RESULT|     )|SCRIPT ERROR|res://|out of time" "$OUT/l_$s.log" | tail -${LINES_:-14}; done
