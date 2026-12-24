#!/bin/zsh
# Everything that goes wrong on real home Wi-Fi (about 80 s, no windows). Add a case for every new Wi-Fi bug. Must say ALL GOOD.
#   lost and late messages (tests/badwifi.py sits between the two), the Wi-Fi dying for seven seconds, the host leaving, a friend's computer dying and coming back,
#   a host that opens late, a game that's heard but can't be reached, finding a game when the router eats the shouts, and pressing the menu's own buttons.
# Two copies on one computer can't show what macOS does to an app on a real network: tools/check_lan.sh, and two real computers.
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/raciborz-tests"; mkdir -p "$OUT"; rm -f "$OUT"/x_*.log(N)
B=$((29000 + (RANDOM % 40) * 40))
G=(godot --headless --max-fps 60 --path . -- --probe --no-note)
go() { local log=$1 secs=$2; shift 2; perl -e 'alarm shift; exec @ARGV' $secs $G "$@" >> "$OUT/x_$log.log" 2>&1; }
# name, port, host's flags, friend's flags, [loss% jitter_ms stall_at stall_s]
pair() {
  local n=$1 p=$2 fp=$2 x=(${=5})
  if (( $#x )); then fp=$((p + 1500)); python3 tests/badwifi.py $fp $p $x[1] $x[2] ${x[3]:-0} ${x[4]:-0} 85 > "$OUT/x_$n.link.log" 2>&1 & fi
  go $n.host 85 --host --port=$p --profile=t_x${n}h --name=Boss ${=3} & local h=$!
  sleep 3
  go $n.friend 80 --join=127.0.0.1 --port=$fp --profile=t_x${n}f --name=Pal ${=4}
  wait $h
}
ghost() { local p=$1
  go ghost.host 85 --host --port=$p --profile=t_xgh --name=Boss --test=linkhost --case=ghost & local h=$!
  sleep 3
  go ghost.dead 40 --join=127.0.0.1 --port=$p --keep-rejoin --profile=t_xgf --name=Pal --test=linkfriend --case=ghost
  go ghost.friend 40 --find=again --port=$p --keep-rejoin --profile=t_xgf --name=Pal --test=linkfriend --case=ghost
  wait $h
}
find_() { local n=$1 p=$2          # found in the list, joined with its own button
  go $n.host 22 --host --port=$p --disc-port=$((p+2000)) --profile=t_x${n}h --name=Boss ${=3} & 
  sleep 3; go $n.friend 17 --find --disc-port=$((p+2000)) --profile=t_x${n}f --name=Pal ${=4}; wait
}
late() { go late.friend 30 --join=127.0.0.1 --port=$1 --profile=t_xlf --name=Pal & sleep 10; go late.host 18 --host --port=$1 --profile=t_xlh --name=Boss; wait; }

if [[ -n "$ONLY" ]]; then            # ONLY="find late" tests/badwifi.sh: those, one after another (when something else keeps the computer busy)
  for c in ${=ONLY}; do
    case $c in
      stall) pair stall $((B+4)) "--level=1920 --stage=1 --test=linkhost --case=stall" "--test=linkfriend --case=stall" "0 0 9 7";;
      ages) pair ages $((B+8)) "--level=ages --stage=4 --quick --test=linkhost --case=ages" "--quick --test=linkfriend --case=ages" "3 40";;
      find) find_ find $((B+14));;
      ask) find_ ask $((B+18)) --no-bcast;;
      play) pair play $B "--level=1241 --stage=1 --god --test=host41" "--test=friend41" "6 90";;
      story) pair story $((B+2)) "--level=1794 --stage=1 --god --test=hoststory" "--test=friendstory" "6 90";;
      deaf) find_ deaf $((B+22)) "" --no-ask;;
      late) late $((B+26));;
    esac
    case $c in
      stall|ages|play|story) r=$(for w in host friend; do grep -qE "^RESULT .*: 0 BAD" "$OUT/x_$c.$w.log" || echo "FAILED ($w)"; done);;
      deaf) r=$(grep -q "can hear Boss.s town but can.t reach it" "$OUT/x_deaf.friend.log" || echo FAILED);;
      *) r=$(grep -q "TOWN ready" "$OUT/x_$c.friend.log" && grep -q "The host let me in\|Joining" "$OUT/x_$c.friend.log" || echo FAILED);;
    esac
    echo "$c ${r:-ok}"
  done
  exit
fi
if [[ "$1" != rude ]]; then          # (tests/badwifi.sh rude: only the last four)
(pair play $B "--level=1241 --stage=1 --god --test=host41" "--test=friend41" "6 90") &
(pair story $((B+2)) "--level=1794 --stage=1 --god --test=hoststory" "--test=friendstory" "6 90") &
(pair stall $((B+4)) "--level=1920 --stage=1 --test=linkhost --case=stall" "--test=linkfriend --case=stall" "0 0 9 7") &
(pair bye $((B+6)) "--test=linkhost --case=bye" "--test=linkfriend --case=bye") &
wait
(pair ages $((B+8)) "--level=ages --stage=4 --quick --test=linkhost --case=ages" "--quick --test=linkfriend --case=ages" "3 40") &
(pair treat $((B+10)) "--test=linkhost --case=treat" "--test=linkfriend --case=treat" "6 90") &
(ghost $((B+12))) &
(find_ find $((B+14))) & (find_ ask $((B+18)) --no-bcast) & (find_ deaf $((B+22)) "" --no-ask) &
(late $((B+26))) &
(pair hostfroze $((B+36)) "--freeze=40 --test=linkhost --case=frozen" "--test=linkfriend --case=frozen") &          # (what happened on two real Macs, 22 December 2026)
(pair friendfroze $((B+38)) "--test=linkhost --case=frozen" "--freeze=40 --test=linkfriend --case=frozen") &
wait
fi
# somebody who wants to spoil it: made-up messages, made-up games, knocking all night
(pair rude $((B+28)) "--test=linkhost --case=rude" "--test=linkfriend --case=rude") &
(pair rudelevel $((B+30)) "--level=1920 --stage=3 --test=linkhost --case=rudelevel" "--test=linkfriend --case=rudelevel") &
(go knock.host 40 --host --port=$((B+32)) --profile=t_xkh --code=4321 --name=Boss --test=linkhost --case=knock & sleep 3
 go knock.friend 30 --knock-port=$((B+32)) --profile=t_xkf --name=Pal --test=linkfriend --case=knock; wait) &
(python3 tests/liar.py $((B+34+2000)) 20 & find_ lies $((B+34)); wait) &
wait
bad=0
say() { printf '%-74s %s\n' "$1" "$2"; [[ "$2" == ok ]] || bad=1; }
fine() { for w in host friend; do grep -qE "^RESULT .*: 0 BAD" "$OUT/x_$1.$w.log" || { echo "FAILED ($w)"; return; }; done; grep -qE "SCRIPT ERROR|Parse Error" "$OUT"/x_$1.*.log && echo "FAILED (errors)" || echo ok; }
in2() { grep -q "The host let me in\|Joining" "$OUT/x_$1.friend.log" && grep -q "TOWN ready" "$OUT/x_$1.friend.log" && ! grep -q "SCRIPT ERROR" "$OUT"/x_$1.*.log && echo ok || echo FAILED; }
if [[ "$1" != rude ]]; then
say "1241 with a friend, 6% lost and up to 90 ms late" "$(fine play)"
say "1794, and on to the next phase together, on the same bad Wi-Fi" "$(fine story)"
say "the Wi-Fi dies for 7 s in a level: the screen says so, nobody is thrown out" "$(fine stall)"
say "the host leaves: the friend is told at once, and why" "$(fine bye)"
say "the ending, together" "$(fine ages)"
say "a friend buys pierogi: the host takes the gold, once" "$(fine treat)"
say "a friend's computer dies; one press on Join again and it's all there" "$(fine ghost)"
say "found in the list, joined with its own button" "$(in2 find)"
say "  ... and found by asking, when the router eats the shouts" "$(in2 ask)"
say "a game that's heard but can't be reached: the list says so" "$(grep -q "can hear Boss.s town but can.t reach it" "$OUT/x_deaf.friend.log" && echo ok || echo FAILED)"
say "the host opens 10 s late: joining keeps trying, and gets in" "$(grep -q 'Connected on try [2-9]' "$OUT/x_late.friend.log" && in2 late || echo FAILED)"
say "the host's computer stands still for 40 s loading: the friend still gets in" "$(fine hostfroze)"
say "the friend's stands still for 40 s: nobody throws them out" "$(fine friendfroze)"
fi
say "somebody throws cars about: they stay where they are, and mine is free again" "$(fine rude)"
say "somebody asks for grenades sixty times: three" "$(fine rudelevel)"
say "somebody knocks four hundred times, and fills the seats: told no once" "$(fine knock)"
say "made-up games in the list: the real one is still there to join" "$(in2 lies)"
grep -h "^BAD\|SCRIPT ERROR" "$OUT"/x_*.log | sort | uniq -c | head -20
grep -h "^LINK" "$OUT"/x_*.link.log(N) /dev/null
[[ $bad == 0 ]] && echo "ALL GOOD" || { echo "SOMETHING IS WRONG"; exit 1; }
