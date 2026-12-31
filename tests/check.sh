#!/bin/zsh
# Places, walls, weapons and gold, checked without a window, and that every mesh of every town can be drawn at all (badmesh.gd: in 0.9.24 the houses by the station had no walls). About 40 seconds; must say ALL GOOD each time.
cd "$(dirname "$0")/.."
tests/game.pl 100 --headless --path . -- --test 2>&1 | grep -E "^(ok  |BAD |RESULT)|SCRIPT ERROR|res://"
python3 -I tools/kinds.py --check          # (who comes in which level: made ahead while the town loads)
print -l -- "--today" "--map=east" "--level=1241" "--level=1648" "--level=1683" "--level=1920" "--level=1943" "--level=1945" "--level=1983" "--level=fall" "--level=pocket" "--level=haiti" "--level=grom" | xargs -P 4 -I{} sh -c 'echo "meshes {} $(tests/game.pl 60 --headless --path . -- --test=badmesh {} 2>&1 | grep -E "^BAD|^RESULT|SCRIPT ERROR|out of time")"'
