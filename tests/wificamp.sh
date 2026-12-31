#!/bin/zsh
# 2032 with a friend (no windows, about 40 s): the friend walks up to a camp, cuts the chain, sees the crowd run out; then the siege: the barricade, the rockets, a wave. Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/w32_*.log(N)
B=$((31400 + (RANDOM % 80) * 20))
run() { local log="$OUT/w32_$1.log"; shift; perl -e 'alarm 110; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1 </dev/null; }
run host --host --level=pocket --stage=1 --god --port=$B --disc-port=$((B+1)) --test=wificamp --profile=t_h32 --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=wificamp --profile=t_f32 --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/w32_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/w32_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/w32_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
