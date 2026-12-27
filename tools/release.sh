#!/bin/zsh
# tools/release.sh 0.9.17 0.9.16 notes.md      builds the three apps, checks the Mac one, pushes and publishes it on GitHub as the latest version (the one before becomes a pre-release). The owner has to have agreed.
# First: the version in export_presets.cfg (four places) and scripts/data/game_data.gd, NET_VERSION if messages changed, everything committed. LEVELS="1241:1 fall:1" which levels to load in the built app.
cd "$(dirname "$0")/.."; V=$1; P=$2; N=${3:A}; R=marknakasone85/Fight-for-Raciborz; S=$(mktemp -d)
[ -n "$V" ] && [ -n "$P" ] && [ -f "$N" ] || { echo "release.sh NEW PREVIOUS notes.md"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "commit first"; exit 1; }
[ "$(grep -c "$V" export_presets.cfg)" = 4 ] && grep -q "\"$V\"" scripts/data/game_data.gd || { echo "the version isn't $V everywhere"; exit 1; }
export GH_CONFIG_DIR="$HOME/.gh" GIT_TERMINAL_PROMPT=0
tools/build_apps.sh > $S/build.txt 2>&1 || { echo BUILD FAILED; tail -5 $S/build.txt; exit 1; }
mkdir $S/app; unzip -q builds/Fight-for-Raciborz-macOS.zip -d $S/app; A=$(ls -d $S/app/*.app); codesign --verify --deep "$A" && echo signed || exit 1
grep -qa "data/sounds/cheer_0" "$A"/Contents/Resources/*.pck && echo "the recorded sounds are in it" || { echo "NO SOUNDS in the app"; exit 1; }
grep -qa "art/heads/you0" "$A"/Contents/Resources/*.pck && echo "the heads are in it" || { echo "NO HEADS in the app"; exit 1; }
E=$(ls "$A"/Contents/MacOS/* | head -1)
i=0; bad=0; for q in ${=LEVELS:-"1241:1 1683:1 1945:2 fall:1 pocket:1 dragon:1"}; do i=$((i+1)); "$E" --headless --quit-after 900 -- --probe --no-note --host --port=$((29000+i*10)) --disc-port=$((29005+i*10)) --profile=t_app$i --level=${q%:*} --stage=${q#*:} > $S/app_$i.txt 2>&1 & [ $((i%3)) = 0 ] && wait; done; wait
for k in {1..$i}; do grep -q "TOWN ready" $S/app_$k.txt && ! grep -q "SCRIPT ERROR" $S/app_$k.txt || { echo "app $k BAD"; bad=1; }; done; [ $bad = 0 ] && echo "$i levels load" || exit 1
git fetch -q; git diff origin/main..HEAD -- . ':!tools/release.sh' | grep "^+" | grep -niE "[a-z]@gmail|/Users/[a-z]|192\.168|password *=|ghp_[A-Za-z0-9]|BEGIN .*KEY" | head -3 | grep . && { echo "something private"; exit 1; }
git log origin/main..HEAD --format='%ae' | grep -v noreply && exit 1
git push -q origin main && gh release create v$V builds/*.zip --repo $R --target "$(git rev-parse HEAD)" --title "The Fight for Racibórz $V" --notes-file "$N" --latest && gh release edit v$P --repo $R --prerelease || exit 1
gh release view v$V --repo $R --json assets -q '.assets[]|.digest' | sed 's/sha256://' | sort > $S/d1; shasum -a 256 builds/*.zip | cut -c1-64 | sort > $S/d2; cmp $S/d1 $S/d2 && echo "digests match" || exit 1
gh release list --repo $R --limit 2; for f in macOS Windows Linux; do curl -sIL -o /dev/null -w "$f %{http_code}\n" https://github.com/$R/releases/latest/download/Fight-for-Raciborz-$f.zip; done; rm -rf $S; echo RELEASED
