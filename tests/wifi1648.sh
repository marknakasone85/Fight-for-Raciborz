#!/bin/zsh
# 1648 with a friend (no windows, about 60 s): the friend joins, buys a horn bow, shoots a Cossack, gets paid, follows the host
# to the wagon fort and shakes the colonel's hand. Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/w48_*.log(N)
B=$((33000 + (RANDOM % 80) * 20))
run() { local log="$OUT/w48_$1.log"; shift; perl -e 'alarm 140; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
run host --host --level=1648 --stage=1 --god --port=$B --disc-port=$((B+1)) --test=host48 --profile=t_host48 --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=friend48 --profile=t_f48 --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/w48_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/w48_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/w48_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
