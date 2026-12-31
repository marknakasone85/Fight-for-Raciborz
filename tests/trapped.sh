#!/bin/zsh
# Nobody ends up inside a building, in every stage (tests/trapped.gd). About half a minute.     tests/trapped.sh ["1683 2" ...]     AT_ONCE=5
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/tr_*.log(N)
j=("$@"); (( $#j )) || j=("fall 1" "fall 2" "fall 3" "fall 4" "allotment 1" "allotment 2" "1241 1" "1241 2" "1241 3" "1241 4" "1648 1" "1648 2" "1648 3" "maze 1" "maze 2" "maze 3" "maze 4" "1683 1" "1683 2" "1683 3" "1794 1" "1794 2" "1794 3" "1794 4" "haiti 1" "haiti 2" "haiti 3" "1920 1" "1920 2" "1920 3" "1921 1" "1921 2" "1921 3" "1943 1" "1943 2" "1943 3" "1945 1" "1945 2" "1945 3" "1981 1" "1981 2" "1981 3" "1983 1" "1983 2" "1983 3" "grom 1" "grom 2" "grom 3" "grom 4" "pocket 1" "pocket 2" "pocket 3" "pocket 4" "hunt 1" "beasts 1" "beasts 2" "beasts 3" "dragon 1" "dragon 2" "dragon 3" "brewery 1" "brewery 2" "teams 1")
print -l $j | xargs -P ${AT_ONCE:-5} -L 1 sh -c 'tests/game.pl 60 --headless --path . -- --test=trapped --level=$0 --stage=$1 > "'"$OUT"'/tr_$0_$1.log" 2>&1'
b=0; for x in $j; do set -- ${=x}; grep -hE "^ok |^BAD|SCRIPT ERROR|out of time" "$OUT/tr_$1_$2.log" || echo "NOTHING from $x"; grep -q "RESULT ALL GOOD" "$OUT/tr_$1_$2.log" || b=1; done
[[ $b == 0 ]] && echo "ALL GOOD" || { echo "SOMETHING IS WRONG"; exit 1; }
