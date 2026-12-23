#!/bin/zsh
# A friend and the high ground (1945), and a friend and the dragon (no windows, about 40 s, both at once). Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/wh_*.log(N)
B=$((36600 + (RANDOM % 80) * 20))
run() { local log="$OUT/wh_$1.log"; shift; perl -e 'alarm 140; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
two() { run $1_host --host --level=$1 --stage=$2 --god --port=$3 --disc-port=$(($3+1)) --test=hosthigh --profile=t_hh$1 --name=Boss & local h=$!
  sleep 3; run $1_friend --join=127.0.0.1 --port=$3 --test=friendhigh --profile=t_fh$1 --name=Pal; wait $h; }
two 1945 3 $B & two dragon 1 $((B+6)) & wait
grep -hE "^(ok  |BAD |RESULT)|SCRIPT ERROR|Parse Error" "$OUT"/wh_*.log
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/wh_*.log | wc -l)
if [[ $good -eq 4 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/wh_*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG"; exit 1; fi
