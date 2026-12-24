#!/bin/zsh
# Can you walk into every armoury and inn, buy something, rest, read the board and walk out? (about 3 minutes; AT_ONCE=5)     tests/lodgecheck.sh ["1241 1" ...]
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/lc_*.log(N)
j=("$@"); (( $#j )) || j=("fall 1" "fall 2" "fall 3" "fall 4" "allotment 1" "allotment 2" "1241 1" "1241 2" "1241 3" "1648 1" "1648 2" "1648 3" "maze 1" "maze 2" "maze 3" "maze 4" "1683 1" "1683 3" "1794 1" "1794 2" "haiti 1" "haiti 2" "haiti 3" "1920 1" "1920 2" "1921 1" "1921 3" "1943 1" "1943 2" "1943 3" "1945 1" "1945 2" "1945 3" "1981 1" "1981 2" "1981 3" "1983 1" "1983 2" "1983 3" "grom 1" "grom 4" "pocket 1" "hunt 1" "hunt 2" "hunt 3" "beasts 1" "beasts 2" "beasts 3" "dragon 1" "dragon 2" "dragon 3" "brewery 1")
print -l $j | xargs -P ${AT_ONCE:-5} -L 1 sh -c 'tests/game.pl 170 --headless --path . -- --test=lodgecheck --level=$0 --stage=$1 > "'"$OUT"'/lc_$0_$1.log" 2>&1'
n=0; for x in $j; do set -- ${=x}; f="$OUT/lc_$1_$2.log"; grep -q "RESULT ALL GOOD" $f && n=$((n+1)) || { echo "== $x"; grep -E "^BAD|SCRIPT|out of time|RESULT" $f | head -6 | cut -c1-150; }; done
echo "$n of $#j stages: every house can be used"
