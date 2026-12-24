#!/bin/zsh
# Several copies of the game on this computer, playing together (no windows, about 30 s). Must say ALL GOOD.
#   (1241 has its own: tests/wifi1241.sh)
#   1. a friend finds the town in the list, plays, leaves, comes back and still has their gold
#   2. four people at once        3. a wrong code is turned away
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/w_[014]*.log(N)
B=$((26000 + (RANDOM % 80) * 20))
run() { local log="$OUT/w_$1.log"; shift; perl -e 'alarm 100; exec @ARGV' godot --headless --max-fps 60 --path . -- --probe "$@" > "$log" 2>&1; }
one() {
  run 1host --host --port=$B --disc-port=$((B+1)) --test=host --again --profile=t_host --name=Boss & local h=$!
  sleep 3
  run 1friend --join=find --port=$B --disc-port=$((B+1)) --test=friend --fighter --profile=t_pal --name=Pal
  run 1again --join=127.0.0.1 --port=$B --test=friend --again --profile=t_pal --name=Pal
  wait $h
}
four() {
  run 4host --host --port=$((B+5)) --friends=3 --test=host --profile=t_host4 --name=Boss & local h=$!
  sleep 3
  for i in 1 2 3; do run 4friend$i --join=127.0.0.1 --port=$((B+5)) --friends=3 --test=friend $([[ $i == 1 ]] && echo --fighter) --profile=t_f$i --name=F$i & done
  wait
}
code() {
  run 0host --host --code=1234 --port=$((B+9)) --profile=t_hostc --name=Boss &
  sleep 3
  run 0wrong --join=127.0.0.1 --code=9999 --port=$((B+9)) --profile=t_wrong --name=Guess &
  for i in {1..60}; do grep -q "Wrong code\|TOWN ready" "$OUT/w_0wrong.log" 2>/dev/null && break; sleep 0.5; done; sleep 1; pkill -f -- "--port=$((B+9)) "; wait 2>/dev/null
}
one & four & code & wait
grep -hE "^(ok  |BAD |RESULT|FOUND)|SCRIPT ERROR|Parse Error" "$OUT"/w_[14]*.log
if grep -q "Wrong code" "$OUT/w_0wrong.log"; then echo "ok   a wrong code is turned away"; else echo "BAD  the wrong code wasn't turned away"; fi
grep -q "TOWN ready" "$OUT/w_0wrong.log" && { echo "BAD  somebody with a wrong code got in"; exit 1; }
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/w_[14]*.log | wc -l)
if [[ $good -eq 7 ]] && grep -q "Wrong code" "$OUT/w_0wrong.log" && ! grep -qE "SCRIPT ERROR" "$OUT"/w_[014]*.log; then echo "ALL GOOD"; else echo "SOMETHING IS WRONG ($good of 7 finished clean)"; exit 1; fi
