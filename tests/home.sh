#!/bin/zsh
# Your house on the Rynek, full and empty (20 s).     tests/home.sh           tests/home.sh --pictures: a window off the screen, shots/home_*.jpg
cd "$(dirname "$0")/.."
U="$HOME/Library/Application Support/Godot/app_userdata/The Fight for Racibórz"; mkdir -p "$U"
python3 -I - "$U/profile_t_home.json" "$U/profile_t_home0.json" <<'P'
import json, sys
w = {"fall": "grot", "allotment": "vis100", "1241": "sword", "1648": "hornbow", "maze": "nadziak", "1683": "koncerz", "1794": "kosa", "haiti": "charleville", "1920": "wz29", "1921": "revolver", "1943": "vis", "1945": "blyskawica", "1981": "hockey", "1983": "axe", "grom": "mp5", "pocket": "ukm"}
json.dump({"name": "Test", "ready": "", "levels": {k: {"stage": 3, "won": 1} for k in w}, "kept": {k: {"id": v, "up": 1} for k, v in w.items()}, "with": "", "relics": {k: True for k in w}}, open(sys.argv[1], "w"))
json.dump({"name": "Test"}, open(sys.argv[2], "w"))
P
run() { tests/game.pl 110 "$@" 2>&1 | grep -E "^ok|^BAD|RESULT|SCRIPT|res://|^     |out of time"; }
if [[ $1 == --pictures ]]; then run --path . --resolution 1280x720 --position 3200,2200 -- --test=home --nolevel --profile=t_home --no-note; exit; fi
run --headless --path . -- --test=home --nolevel --profile=t_home & run --headless --path . -- --test=home --nolevel --profile=t_home0 & wait
