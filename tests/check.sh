#!/bin/zsh
# Places, walls, weapons and gold, checked without a window. About 20 seconds; must say ALL GOOD.
cd "$(dirname "$0")/.."
perl -e 'alarm 100; exec @ARGV' godot --headless --path . -- --test 2>&1 | grep -E "^(ok  |BAD |RESULT)|SCRIPT ERROR|res://"
