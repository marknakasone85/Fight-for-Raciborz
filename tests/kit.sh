#!/bin/zsh
# Everything you can buy, carry, eat, set or ride in 1241, tried one by one (no window, about 30 s). Must say ALL GOOD.
cd "$(dirname "$0")/.."
tests/game.pl 90 --headless --path . -- --test=kit1241 --year=1241 --stage=1 --god 2>&1 | grep -E "^(ok  |BAD |RESULT)|SCRIPT ERROR|res://|out of time"
