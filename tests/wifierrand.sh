#!/bin/zsh
# Over the Wi-Fi (no windows, about 35 s): a friend brings a weapon of their own, reads the notice board, brings the goat home, finds the hidden casket and keeps a weapon. Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/er_*.log(N)
B=$((31300 + (RANDOM % 80) * 20))
U="$HOME/Library/Application Support/Godot/app_userdata/The Fight for Racibórz"; mkdir -p "$U"
echo '{"name": "Pal", "bank": 500.0, "kept": {"1241": {"id": "sword", "up": 2}, "fall": {"id": "grot", "up": 1}}, "with": "fall", "relics": {}}' > "$U/profile_t_ferr.json"
rm -f "$U/profile_t_herr.json"
run() { local log="$OUT/er_$1.log"; shift; perl -e 'alarm 110; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
run host --host --level=1648 --stage=1 --god --port=$B --disc-port=$((B+1)) --test=hosterrand --profile=t_herr --name=Boss & h=$!
sleep 3
run friend --join=127.0.0.1 --port=$B --test=frienderrand --profile=t_ferr --name=Pal
wait $h
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/er_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/er_*.log | wc -l)
if [[ $good -eq 2 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/er_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
