#!/bin/zsh
# Every level's feast: does anybody stand inside somebody else, in a table, or walk on the spot? (about a minute) Each must say "0 wrong".
cd "$(dirname "$0")/.."
j=("$@"); (( $#j )) || j=("1241 4" "1648 3" "maze 4" "1683 3" "1794 4" "haiti 3" "1920 3" "1921 3" "1943 3" "1945 3" "1981 3" "1983 3" "grom 4" "fall 4" "allotment 2" "pocket 3" "hunt 3" "beasts 3" "dragon 3" "brewery 2")
print -l $j | xargs -P ${AT_ONCE:-4} -L 1 sh -c 'tests/game.pl 80 --headless --fixed-fps 60 --path . -- --test=feastcheck --level=$0 --stage=$1 2>&1 | grep -E "^FEAST|SCRIPT ERROR|  at: .*res://|out of time"'
