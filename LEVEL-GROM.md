# GROM, 1994 to 2013 (asked)
Between 1983 and 2032 there was a gap. The owner's idea: free Poland rebuilds its army, and GROM, its special unit, helps its European and American allies on missions like the real ones. Short, beside the allies, and with pierogi.

`scripts/level_grom.gd` ("grom", told with level_story.gd), `scripts/era_grom.gd` (/root/Town/EraGrom), `tools/grom.py` -> `data/grom.bin`: one made-up map, four places with a mountain ridge between them (year 2003 in town.gd, `town.map` "grom").

| | Where | What you do | What it's about |
|---|---|---|---|
| 1 | Haiti, September 1994 | unload medicine, walk doctors to the hospital, light, water, pierogi, and an old man in Cazale | nobody shoots at anybody. Cazale is where descendants of the Poles of 1802 live |
| 2 | Eastern Slavonia, June 1997 | get ready unseen, stop a car, open its door | the arrest of a man indicted in The Hague. Seen? Then his bodyguards come |
| 3 | The Gulf, 20 March 2003 | take an oil terminal with the SEALs, cut the charges, hold it, breakfast | by some accounts it was taken without a shot: the game adds the fight, and says so |
| 4 | Afghanistan | the gate, the kidnappers' leader, twenty hostages to the helicopter | GROM freed about twenty hostages there |

**Keep it so:** the enemy is never a nation or a faith (a dictator's guards, an accused man's bodyguards, kidnappers). In Haiti nobody fights Haitians. Real people are named only in "what's true". Facts were checked in December 2026
(Wikipedia in English and Polish: GROM, Umm Qasr, Uphold Democracy, Slavko Dokmanović, Petelicki, the Silent Unseen); where sources disagree, the text says "about" or "by some accounts".

The terminal is ground raised out of the sea, covered with plates; railings and an invisible net (layer 16) keep walkers on it.
Checks: `tests/story.sh grom` (four stages, a minute or so), `--test=tour --at="name,x,z,yaw"` (pictures), `tests/snags.sh "grom 3"`.
