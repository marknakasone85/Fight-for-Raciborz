#!/bin/zsh
# A computer player plays phases 3 to 8 (the levels told as a list), four stages at a time, faster than real time. Every stage must say ALL GOOD.
#   tests/story.sh                  the maze and phases 3 to 8        tests/story.sh 1683 1794      these ones
#   ONLY=2 tests/story.sh 1945 --chatty                   one stage, with what it's doing
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
levels=(); flags=()
for a in "$@"; do [[ $a == --* ]] && flags+=$a || levels+=$a; done
[[ ${#levels} -eq 0 ]] && levels=(maze 1683 1794 haiti 1920 1921 1943 1945 1981 1983 grom beasts dragon brewery)
jobs_=()
for l in $levels; do for s in ${=ONLY:-1 2 3}; do jobs_+="$l $s"; done; [[ ( $l == maze || $l == grom || $l == 1794 ) && -z $ONLY ]] && jobs_+="$l 4"; done; jobs_=(${jobs_:#brewery 3})
print -l $jobs_ | xargs -P ${AT_ONCE:-4} -L 1 sh -c 'tests/game.pl '"${LIMIT:-170}"' --headless --fixed-fps 60 --path . -- --test=play_story --level=$0 --stage=$1 --gold=90 '"${flags[*]}"' > "'"$OUT"'/s_$0_$1.log" 2>&1'
for j in $jobs_; do set -- ${=j}; echo "--- $1 stage $2"; grep -E "^(ok  |BAD |RESULT|     )|SCRIPT ERROR|  at: .*res://|out of time" "$OUT/s_$1_$2.log" | tail -${LINES_:-8}; done
