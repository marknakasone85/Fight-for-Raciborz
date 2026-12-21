#!/bin/zsh
# Does the game load without script errors? (a few seconds)   tests/loads.sh [--year=1241]
cd "$(dirname "$0")/.."
tests/game.pl 40 --headless --path . -- --test=loads "$@" 2>&1 | grep -E "SCRIPT|res://|TOWN|ERROR|LOADED" | head -${LINES_:-14}
