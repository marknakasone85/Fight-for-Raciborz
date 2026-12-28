#!/bin/zsh
# Your money goes with you from age to age (no window, about 30 s). Must say ALL GOOD.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"
U="$HOME/Library/Application Support/Godot/app_userdata/The Fight for Racibórz"; rm -f "$U/profile_t_purse.json"
run() { tests/game.pl 60 --headless --path . -- --test=purse --profile=t_purse --nocuts "$@" 2>&1 | grep -E "^(ok|BAD|RESULT|CARRY)|SCRIPT ERROR|out of time" | tee "$OUT/purse.log"; cat "$OUT/purse.log" >> "$OUT/purse_all.log"; }
: > "$OUT/purse_all.log"
run --part=1 --level=1683 --stage=1
run --part=2 --level=1794 --stage=1 --want=$(grep CARRY "$OUT/purse.log" | cut -d' ' -f2)
run --part=3 --level=1920 --stage=1
[[ $(grep -c "RESULT: 0 BAD" "$OUT/purse_all.log") -eq 3 ]] && ! grep -qE "SCRIPT ERROR|out of time" "$OUT/purse_all.log" && echo "ALL GOOD" || { echo "SOMETHING IS WRONG"; exit 1; }
