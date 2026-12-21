#!/bin/zsh
# Films the computer player: a picture every 7 seconds of the game into shots/film<stage>_NN.jpg, in windows off the
# edge of the screen, two stages at a time, about three times faster than real time.   tests/film.sh 1 2
cd "$(dirname "$0")/.."
mkdir -p shots; G=(40 60 80 90)
for s in "$@"; do
  rm -f shots/film${s}_*.jpg(N)
  tests/game.pl 85 --path . --audio-driver Dummy --disable-vsync --fixed-fps 20 --resolution 1600x900 --position 3200,2200 -- --test=play1241 --year=1241 --stage=$s --gold=$G[$s] --film="$PWD/shots" 2>&1 | grep -E "^(ok  |BAD )|SCRIPT|res://|out of time" &
done
wait
