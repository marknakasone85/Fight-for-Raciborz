#!/bin/zsh
# 2032's last job with a friend (no windows, about 50 s): the friend plugs Liberty into Harmonia's mast, sees the machines fall over, and pulls a drive out of one. Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/m32_*.log(N)
B=$((33100 + (RANDOM % 80) * 20))
run() { local log="$OUT/m32_$1.log"; shift; perl -e 'alarm 110; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1 </dev/null; }
run host --host --level=pocket --stage=4 --god --port=$B --disc-port=$((B+1)) --test=wifimast --profile=t_hm32 --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=wifimast --profile=t_fm32 --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/m32_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/m32_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/m32_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
