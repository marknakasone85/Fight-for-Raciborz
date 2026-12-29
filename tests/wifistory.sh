#!/bin/zsh
# Phases 3 to 8 with a friend (no windows, about 40 s): the friend joins 1794, works at the forge, fires a cannon over the river, and goes on to Haiti with the host. Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/y_*.log(N)
B=$((34800 + (RANDOM % 80) * 20))
run() { local log="$OUT/y_$1.log"; shift; perl -e 'alarm 140; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
run host --host --level=1794 --stage=1 --god --port=$B --disc-port=$((B+1)) --test=hoststory --profile=t_hoststory --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=friendstory --profile=t_fstory --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/y_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/y_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/y_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
