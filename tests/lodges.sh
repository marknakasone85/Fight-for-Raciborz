#!/bin/zsh
# Finds a place for the armouries and the inns near where every stage begins and writes scripts/data/lodges.gd (about 2 minutes). Then: tests/snags.sh --more
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests/lodges"; mkdir -p "$OUT"; rm -f "$OUT"/*(N)
print "extends RefCounted\nconst OF := {}" > scripts/data/lodges.gd          # (looked for on empty ground)
j=("fall 1" "fall 2" "fall 3" "fall 4" "allotment 1" "allotment 2" "1241 1" "1241 2" "1241 3" "1241 4" "1648 1" "1648 2" "1648 3" "maze 1" "maze 2" "maze 3" "maze 4" "1683 1" "1683 2" "1683 3" "1794 1" "1794 2" "1794 3" "1794 4" "haiti 1" "haiti 2" "haiti 3" "1920 1" "1920 2" "1920 3" "1921 1" "1921 2" "1921 3" "1943 1" "1943 2" "1943 3" "1945 1" "1945 2" "1945 3" "1981 1" "1981 2" "1981 3" "1983 1" "1983 2" "1983 3" "grom 1" "grom 4" "pocket 1" "pocket 2" "pocket 3" "pocket 4" "hunt 1" "hunt 2" "hunt 3" "beasts 1" "beasts 2" "beasts 3" "dragon 1" "dragon 2" "dragon 3" "brewery 1")
print -l $j | xargs -P ${AT_ONCE:-5} -L 1 sh -c 'tests/game.pl 80 --headless --path . -- --test=lodges --level=$0 --stage=$1 --out="'"$OUT"'/$0_$1.txt" > "'"$OUT"'/$0_$1.log" 2>&1'
python3 -I tools/lodges.py "$OUT"
