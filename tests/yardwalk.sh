#!/bin/zsh
# Walks into every playground, pitch, monument, petrol station of 2026 from four sides and out again (tests/yardwalk.gd), on both maps, in parts (about 4 minutes, 2 at a time; AT_ONCE=4)
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
j=("$@"); (( $#j )) || j=("centre 0/8" "centre 1/8" "centre 2/8" "centre 3/8" "centre 4/8" "centre 5/8" "centre 6/8" "centre 7/8" "east 0/6" "east 1/6" "east 2/6" "east 3/6" "east 4/6" "east 5/6")
print -l $j | xargs -P ${AT_ONCE:-2} -L 1 sh -c 'n=$(echo $1 | tr / _); tests/game.pl 115 --headless --fixed-fps 60 --path . -- --test=yardwalk --map=$0 --part=$1 > "'"$OUT"'/yw_$0_$n.log" 2>&1 </dev/null'
b=0; for x in $j; do set -- ${=x}; f="$OUT/yw_$1_${2/\//_}.log"; grep -hE "^ok|^BAD|stuck at|SCRIPT ERROR|out of time" "$f" | sed "s#^#$x: #"; grep -q "RESULT ALL GOOD" "$f" || b=1; done
[[ $b == 0 ]] && echo "ALL GOOD" || { echo "SOMETHING IS WRONG"; exit 1; }
