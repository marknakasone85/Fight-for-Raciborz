#!/bin/zsh
# Where would somebody get stuck? Every level and stage: is anything solid standing on the paths, and can a body get from square to square? (about a minute)
#   tests/snags.sh                all of them        tests/snags.sh "1683 2" "fall 1"        these        HEADLESS=... --most=5000 shows more places
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/g_*.log(N)
bake=; [[ "$1" == --bake || "$1" == --more ]] && { bake=1; [[ "$1" == --more ]] && FLAGS="$FLAGS --more"; shift; rm -f "$OUT"/*.snags(N); }          # --bake: write them all down in data/snags.bin, and look again
jobs_=("$@")
(( $#jobs_ )) || jobs_=("fall 1" "allotment 1" "1241 1" "1241 3" "1648 1" "1648 2" "1648 3" "maze 1" "maze 2" "maze 3" "maze 4" "1683 1" "1683 2" "1683 3" "1794 1" "1794 2" "1794 3" "1794 4" "haiti 1" "haiti 2" "haiti 3" "1920 1" "1920 2" "1920 3" "1921 1" "1921 2" "1921 3" "1943 1" "1943 2" "1943 3" "1945 1" "1945 2" "1945 3" "1981 1" "1981 2" "1981 3" "1983 1" "1983 2" "1983 3" "grom 1" "grom 2" "grom 3" "grom 4" "pocket 1" "pocket 4" "hunt 1" "beasts 1" "beasts 2" "beasts 3" "dragon 1" "dragon 2" "dragon 3" "brewery 1" "brewery 2" "teams 1")
print -l $jobs_ | xargs -P ${AT_ONCE:-4} -L 1 sh -c 'tests/game.pl 60 --headless --path . -- --test=snags --level=$0 --stage=$1 '"${FLAGS:-} ${bake:+--bake=$OUT/\$0_\$1.snags}"' > "'"$OUT"'/g_$0_$1.log" 2>&1'
if [[ -n $bake ]]; then
  grep -hE "^BAKED|SCRIPT ERROR|Parse Error" "$OUT"/g_*.log
  tests/game.pl 60 --headless --path . -- --test=snags --level=1241 --stage=1 --merge="$OUT" ${=FLAGS} 2>&1 | grep -E "MERGED|SCRIPT|Error"; 
  [[ "$FLAGS" == *--more* ]] || exec "$0" --more          # (shutting some shows others: twice)
  FLAGS= exec "$0"
fi
for j in $jobs_; do set -- ${=j}; grep -hE "^SNAGS|^   (in|gaps): .*\(|SCRIPT ERROR" "$OUT/g_$1_$2.log" || echo "NOTHING from $j"; done
