#!/bin/zsh
# A team fight with a friend (no windows, about 40 s): the friend joins as a Red, shoots the host down; the host shoots back.
# Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/t_*.log(N)
B=$((31200 + (RANDOM % 80) * 20))
run() { local log="$OUT/t_$1.log"; shift; perl -e 'alarm 100; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
run host --host --level=teams --stage=1 --port=$B --disc-port=$((B+1)) --test=hostteams --profile=t_hostteams --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=friendteams --profile=t_fteams --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/t_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/t_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/t_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
