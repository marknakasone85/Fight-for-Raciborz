#!/bin/zsh
# Double-click to walk around Racibórz. (The first time: right-click > Open.)
cd "$(dirname "$0")"
G="$(command -v godot || ls /opt/homebrew/bin/godot /usr/local/bin/godot /Applications/Godot.app/Contents/MacOS/Godot 2>/dev/null | head -1)"
if [[ -z "$G" ]]; then
  echo "This game needs Godot 4.8. Install it with:  brew install --cask godot"
  read -k1 "?Press any key to close."
  exit 1
fi
# pictures the game uses are converted for it the first time, and again whenever one has changed
if [[ ! -d .godot/imported || -n "$(find art data -newer .godot/imported -print -quit 2>/dev/null)" ]]; then
  "$G" --headless --path . --import >/dev/null 2>&1; touch .godot/imported
fi
# (what went wrong, if something did, is in this file: it stays on this computer)
mkdir -p shots; exec "$G" --path . --log-file "$PWD/shots/last-game.log"
