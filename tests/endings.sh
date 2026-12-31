#!/bin/zsh
# The ending of every level plays to its end, without a window (about 40 s). Pictures of one: tests/game.pl 230 --path . ... -- --test=ending --cuts --level=pocket --stage=4
cd "$(dirname "$0")/.."
print -l "1241 4" "1648 3" "maze 4" "1683 3" "1794 4" "haiti 3" "1920 3" "1921 3" "1943 3" "1945 3" "1981 3" "1983 3" "grom 4" "fall 4" "allotment 2" "hunt 3" "beasts 3" "dragon 3" "brewery 2" "pocket 4" |
  xargs -P ${AT_ONCE:-6} -L 1 zsh -c 'tests/game.pl 90 --headless --fixed-fps 60 --path . -- --test=ending --cuts --level=$0 --stage=$1 2>&1 | grep -E "ENDING|SCRIPT|res://|out of time" | sort | uniq -c | cut -c1-170 | head -5' | tee /tmp/raciborz_endings.$$
n=$(grep -c "played and ended" /tmp/raciborz_endings.$$); b=$(grep -cE "SCRIPT|BAD|out of time" /tmp/raciborz_endings.$$); rm -f /tmp/raciborz_endings.$$
[[ $n == 20 && $b == 0 ]] && echo "ALL GOOD" || echo "PROBLEMS: $n of 20, $b errors"
