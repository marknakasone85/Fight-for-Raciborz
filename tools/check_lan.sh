#!/bin/zsh
# Does this Mac let the built app use the Wi-Fi? Starts it the way a double-click does (a program started from a shell borrows the shell's permission, so
# the tests can't see this), listens for 12 seconds, and says what it could send. If the Mac asks about devices on the local network, that question is for the owner.
cd "$(dirname "$0")/.."
APP="$PWD/builds/mac/Fight for Raciborz.app"
BIN="$APP/Contents/MacOS/$(ls -1 "$APP/Contents/MacOS/" | head -1)"
LOG="$HOME/Library/Application Support/Godot/app_userdata/The Fight for Racibórz/connection_test_lan.log"
rm -f "$LOG"
echo "program ID: $(dwarfdump --uuid "$BIN" | awk '/arm64/{print $2}')  (Godot's own, shared by every game, starts 4C4C44)"
open -n -g "$APP" --args --headless -- --no-note --lan-check --profile=test_lan
sleep 12
pkill -f -- "--lan-check --profile=test_lan"
grep -h 'Sending on the Wi-Fi\|keeping the game\|lets the game' "$LOG" | cut -c1-170 | sort -k2 | uniq -c -f1
grep -q 'Sending on the Wi-Fi: OK, OK' "$LOG" && echo "THE WI-FI IS OPEN TO THE GAME" || { echo "THE MAC IS KEEPING THE GAME OFF THE WI-FI (or nobody has pressed Allow yet)"; exit 1; }
