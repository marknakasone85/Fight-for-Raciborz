#!/bin/zsh
# The Fall with a friend (no windows, about 40 s): the friend joins, loads the handcart, gets the Grot, shoots a soldier,
# gets angry, carries a wounded man, is knocked down and helped up. Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/u_*.log(N)
B=$((29400 + (RANDOM % 80) * 20))
run() { local log="$OUT/u_$1.log"; shift; perl -e 'alarm 100; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
run host --host --year=2027 --stage=1 --god --port=$B --disc-port=$((B+1)) --test=host27 --profile=t_host27 --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=friend27 --profile=t_f27 --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/u_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/u_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/u_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
