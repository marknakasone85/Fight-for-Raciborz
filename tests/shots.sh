#!/bin/zsh
# Pictures of the town in a window off the edge of the screen.  tests/shots.sh [names,with,commas] [extra flags]
cd "$(dirname "$0")/.."
mkdir -p shots
perl -e 'alarm 110; exec @ARGV' godot --path . --resolution 1600x900 --position 3200,2200 -- --shots="$PWD/shots" ${1:+--only=$1} ${@:2} 2>&1 | grep -E "TOWN|SHOT|ERROR|error|Parse|SHADER|at:" | head -40
