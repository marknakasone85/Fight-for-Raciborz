#!/bin/zsh
# Has every mission its own season from its first second? (1 minute, two games at a time; see tests/seasoncheck.gd)   tests/seasons.sh [level:stage ...]
cd "$(dirname "$0")/.."
one() { nice tests/game.pl 90 --headless --path . -- --test=seasoncheck --level=${1%:*} --stage=${1#*:} </dev/null 2>&1 | grep -E " SEASON|SCRIPT|out of time" | head -3; }
if [[ $1 == --one ]]; then one $2; exit; fi
N=$(( $# ? $# : 18 )); print -l ${@:-fall:1 hunt:1 hunt:4 allotment:1 pocket:1 pocket:2 pocket:3 pocket:4 1920:1 1921:1 1945:1 1981:1 1983:1 beasts:1 brewery:1 dragon:1 1241:1 1648:1} | xargs -P 2 -n 1 tests/seasons.sh --one | tee ${TMPDIR:-/tmp}/seasons.txt
[[ $(grep -c "^ok" ${TMPDIR:-/tmp}/seasons.txt) == ${N} ]] && ! grep -q BAD ${TMPDIR:-/tmp}/seasons.txt && echo "ALL GOOD" || echo "SOMETHING'S WRONG (how many were ok: $(grep -c '^ok' ${TMPDIR:-/tmp}/seasons.txt))"
