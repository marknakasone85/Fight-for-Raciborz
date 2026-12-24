#!/bin/zsh
# 1241 with a friend (no windows, about 40 s): the friend joins the level, buys a spear, knocks a raider down, gets paid,
# is knocked down and helped up. Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/v_*.log(N)
B=$((27700 + (RANDOM % 80) * 20))
run() { local log="$OUT/v_$1.log"; shift; perl -e 'alarm 100; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
run host --host --year=1241 --stage=1 --god --port=$B --disc-port=$((B+1)) --test=host41 --profile=t_host41 --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=friend41 --replay --profile=t_f41 --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/v_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/v_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/v_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
