#!/bin/zsh
# Makes the game as apps that don't need Godot, into builds/ (not committed): Mac, Windows and Linux. About 20 seconds, then the zips.
#   tools/build_apps.sh           all three        tools/build_apps.sh macOS        one of them (macOS, Windows, Linux)
# Needs Godot 4.8 with its export templates. The apps aren't signed by Apple or Microsoft: on a Mac, System Settings > Privacy & Security > Open Anyway the first time. They're on GitHub as releases: gh release create vX.Y.Z builds/*.zip (ask the owner first).
cd "$(dirname "$0")/.."
mkdir -p builds/mac "builds/windows/Fight for Raciborz" "builds/linux/Fight for Raciborz"; touch builds/.gdignore
godot --headless --path . --import >/dev/null 2>&1
for w in ${@:-macOS Windows Linux}; do for q in ${=w}; do
  case $q in
    macOS) out="builds/mac/Fight for Raciborz.app"; dir=builds/mac; what="Fight for Raciborz.app";;
    Windows) out="builds/windows/Fight for Raciborz/FightForRaciborz.exe"; dir=builds/windows; what="Fight for Raciborz";;
    Linux) out="builds/linux/Fight for Raciborz/FightForRaciborz.x86_64"; dir=builds/linux; what="Fight for Raciborz";;
  esac
  godot --headless --path . --export-release $q "$out" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|export.*fail" && { echo "$q: SOMETHING IS WRONG"; exit 1; }
  [[ -e "$out" ]] || { echo "$q: nothing was made"; exit 1; }
  if [[ $q == macOS ]]; then      # its own program ID: every Godot game has the same one, and macOS then keeps the game off the Wi-Fi without asking (tools/own_uuid.py)
    bin="$out/Contents/MacOS/Fight for Raciborz"       # (plain letters inside the app: with the ó in a file's name Apple's seal doesn't hold, and other Macs call the app damaged)
    mv "$out/Contents/MacOS/"*(.[1]) "$bin"; mv "$out/Contents/Resources/"*.pck(.[1]) "$out/Contents/Resources/Fight for Raciborz.pck"
    plutil -replace CFBundleExecutable -string "Fight for Raciborz" "$out/Contents/Info.plist"
    id="$(defaults read "$PWD/$out/Contents/Info.plist" CFBundleIdentifier)/$(shasum -a 256 "$out/Contents/Resources/"*.pck | head -1 | cut -c1-16)"
    python3 -I tools/own_uuid.py "$bin" "$id" && codesign --force --sign - --options runtime --timestamp=none "$out" 2>/dev/null && codesign --verify --deep --strict "$out" || { echo "macOS: the signing went wrong"; exit 1; }
    dwarfdump --uuid "$bin" | grep -q 4C4C44 && { echo "macOS: it still has Godot's own program ID"; exit 1; }
  fi
  zip="$PWD/builds/Fight-for-Raciborz-$q.zip"; rm -f "$zip"
  if [[ $q == macOS ]]; then ditto -c -k --norsrc --noextattr --keepParent "$out" "$zip"; else (cd $dir && zip -qry "$zip" "$what"); fi
  echo "$q: $(du -h "$zip" | cut -f1)  $zip"
done; done
