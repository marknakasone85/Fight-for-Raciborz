#!/bin/zsh
# The whole story from phase to phase in one sitting (about 40 s, no window). Must say ALL GOOD.
cd "$(dirname "$0")/.."
tests/game.pl 150 --headless --path . -- --test=chain --level=fall --profile=t_chain 2>&1 | grep -E "^(ok  |BAD |RESULT)|SCRIPT ERROR|  at: .*res://|out of time"
