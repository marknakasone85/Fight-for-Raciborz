#!/bin/zsh
# The weapon you bring, every side job and the hidden casket, in every age (about 4 minutes; AT_ONCE=3)      tests/errands.sh ["1241 1" ...]
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/ed_*.log(N)
j=("$@"); (( $#j )) || j=("fall 1" "fall 3" "allotment 1" "allotment 2" "1241 1" "1241 3" "1648 1" "1648 2" "1648 3" "maze 1" "maze 2" "maze 3" "1683 1" "1683 3" "1794 1" "1794 3" "1794 4" "haiti 1" "haiti 2" "haiti 3" "1920 1" "1920 2" "1921 1" "1921 3" "1943 1" "1943 2" "1943 3" "1945 1" "1945 2" "1981 1" "1981 2" "1983 1" "1983 2" "grom 1" "grom 2" "grom 3" "grom 4" "pocket 1" "pocket 3" "pocket 4" "hunt 1" "hunt 3" "beasts 1" "beasts 3" "dragon 1" "dragon 2" "brewery 1")
tests/home.sh > /dev/null
U="$HOME/Library/Application Support/Godot/app_userdata/The Fight for Racibórz"
for q in $j; do cp "$U/profile_t_home.json" "$U/profile_t_ed_${q// /_}.json"; done
print -l $j | xargs -P ${AT_ONCE:-3} -L 1 sh -c 'tests/game.pl 170 --headless --path . -- --test=errands --level=$0 --stage=$1 --profile=t_ed_$0_$1 --bring > "'"$OUT"'/ed_$0_$1.log" 2>&1'
rm -f "$U"/profile_t_ed_*.json
n=0; for x in $j; do set -- ${=x}; f="$OUT/ed_$1_$2.log"; grep -q "RESULT ALL GOOD" $f && n=$((n+1)) || { echo "== $x"; grep -E "^BAD|SCRIPT|out of time|RESULT" $f | head -6 | cut -c1-150; }; done
echo "$n of $#j stages: everything can be done"
