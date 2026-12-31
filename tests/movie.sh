#!/bin/zsh
# Films the game with Godot's movie mode, off the screen, with its own sounds: tests/movie.sh <whole path of a folder> <name> --run=<test> --secs=40 [what that test wants]
#   -> <folder>/<name>.avi and .log (which pictures are worth keeping).   SIZE=1920x1920 films a square, for wide and tall videos at once.   Shots: tests/movie.gd
#   tests/movie.sh ~/Movies/Raciborz/raw oath1683 --run=oath --secs=30 --level=1683 --stage=1
cd "$(dirname "$0")/.."
[[ $1 == /* ]] || { echo "the folder with its whole path, please"; exit 1; }
mkdir -p "$1"; F="${TMPDIR:-/tmp}/fight_film_$2"; rm -rf "${F:?}"; mkdir -p "$F"
for x in $(git ls-files | cut -d/ -f1 | sort -u) .godot; do [[ -e $x ]] && cp -Rc "$x" "$F/"; done          # (Godot films in the size that's written in project.godot: so from a copy, which costs nothing on this disk)
S=${SIZE:-1920x1080}; sed -i '' "s/^window\/size\/viewport_width=.*/window\/size\/viewport_width=${S%x*}/; s/^window\/size\/viewport_height=.*/window\/size\/viewport_height=${S#*x}/" "$F/project.godot"
printf '\n[editor]\n\nmovie_writer/mjpeg_quality=0.94\nmovie_writer/video_quality=0.94\n' >> "$F/project.godot"
nice -n 8 godot --path "$F" --resolution $S --position 3200,2200 --fixed-fps 30 --write-movie "$1/$2.avi" -- --test=movie --sound --profile=t_movie_$2 ${@:3} > "$1/$2.log" 2>&1 </dev/null
grep -E "FILM|SCRIPT|res://" "$1/$2.log" | head; rm -rf "${F:?}"
