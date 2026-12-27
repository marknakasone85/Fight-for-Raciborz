#!/bin/zsh
# The people of every story, stage by stage (about 40 s): there, near you, and the cut-scene's camera sees them.
cd "$(dirname "$0")/.."
o=$(mktemp -d)
python3 -I -c '
import re
s=open("scripts/data/cast.gd").read()
for l in re.split(r"\n\t(?=\")",s)[1:]:
    n=re.match(r"\"(\w+)\"",l).group(1)
    for g in re.findall(r"(?:^\t\t|\{\s*\n?\t*)(\d): \[\[",l,re.M): print(n,g)' > $o/list
xargs -P ${AT_ONCE:-7} -L 1 zsh -c 'tests/game.pl 50 --headless --path . -- --test=cast --level=$0 --stage=$1 > '$o'/$0_$1.txt 2>&1' < $o/list
cat $o/*_*.txt | grep -E "^ok|in the way|BAD|SCRIPT|res://|out of time" | sort | uniq
n=$(grep -l "ALL GOOD" $o/*_*.txt | wc -l | tr -d ' '); all=$(wc -l < $o/list | tr -d ' ')
[ $n = $all ] && echo "ALL GOOD ($all stages)" || echo "PROBLEMS: $n of $all stages good"
