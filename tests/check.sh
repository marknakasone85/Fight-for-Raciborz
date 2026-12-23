#!/bin/zsh
# Places, walls, weapons and gold, checked without a window. About 20 seconds; must say ALL GOOD.
cd "$(dirname "$0")/.."
tests/game.pl 100 --headless --path . -- --test 2>&1 | grep -E "^(ok  |BAD |RESULT)|SCRIPT ERROR|res://"
python3 -I tools/kinds.py --check          # (who comes in which level: made ahead while the town loads)
