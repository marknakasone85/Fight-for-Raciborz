# Phase 2, 1648: the Wild Fields (as built)

East of the town, in June 1648, on the eastern map. `scripts/level_1648.gd`, `scripts/era_1648.gd`; the villages come from
`tools/old_east.py` (`data/1648.bin`). History is loose **(asked)**: the Cossacks never came this far west, but the rest is real (see the end).
*(filled in)* unless marked.

## The country
The eastern map (`data/east.bin`, 4 km round Obora and Brzezie), with 1648 laid over it:
- **Villages where the old village cores are.** Where today's houses stand thickest, a cottage or a barn stood then: log or lime-washed walls,
  thatch or shingles, gables to the lane, fruit trees behind. About 650 in all. Today's estates, factories and roads are gone; the main roads are dusty
  tracks with grass down the middle, the field tracks narrower.
- **Brzezie's church** stands (loosely: it is today's, built 1904-1906), and so does the **long bridge over the old river**, today the Ulga canal,
  made of wood.
- **Fields** in long strips, rye and barley going gold and some still green, the **woods** as they are now, and summer light: a high sun, a long
  gold evening and a short bright night. Thistledown drifts in the air instead of snow.

## The stages
| Stage | Where | What happens |
|---|---|---|
| **1. The bridge** | the long bridge and Obora | Two milk carts went to Obora at dawn and didn't come back. **Tatar lookouts** sit their horses on the far side and watch: stay in one's sight for five seconds and he blows his horn and the riders come (a musket outranges him). Free the carters at Obora and get them back over the bridge with the riders behind you. |
| **2. Corpus Christi** | Brzezie | The village carries the Sacrament to three altars hung with birch boughs, and the Cossacks watch from the hill. **Walk with the procession and don't fire first.** When the last hymn ends they come down, from the east, the north road and the gardens; hold the churchyard with the hajduk and the villagers behind you. If somebody fires first, it starts at once, and they notice. |
| **3. The wagon fort** | the hill above Brzezie | Every wagon in the village chained in a ring, a *tabor*, two ways in. Hold it from noon to dusk: Cossacks at the gap, Tatars riding round shooting over the boards, then **musketeers on the old mound beside the ring, who can see into it: take the mound**. Then the colonel himself. Hurt badly, he throws his sabre down and asks for his wounded: **go out and shake his hand (F)**, or don't. |
| **The end** | the ring, at night | St John's Night: a bonfire, a long table, pierogi and new honey, the eagle banner; on the old river, wreaths with candles. |

## People, weapons, food
- **Theirs:** Cossacks with the sabre (red, blue or green żupans, wide trousers, the topknot and the long moustache, fur kołpaks), Cossack musketeers
  (one slow shot and a white cloud), Tatar horse archers, and **Colonel Ostap Hrycenko** (made up) with a white heron's plume.
- **Ours:** the hajduks, Polish foot soldiers in blue with red caps and muskets; Bartosz their sergeant; Jan the carter; Father Melchior; Old Kuba the
  headman; Zośka the sutler; Mrs Agata at the inn.
- **Weapons (ERAS.md):** the *szabla* you start with; the ***nadziak*** war hammer 45, the **Polish horn bow** 40, the wheel-lock pistol 60, the
  musket 70 (black powder: a deep bang and a cloud). The ***szyszak*** helmet 30 and the breastplate 90. Iron garlic, stake fences, pots of pitch.
- **Food:** rye bread, **pierogi with cabbage and mushrooms**, kiełbasa, honey, Racibórz beer, mead, the healer's herbs.
- **They notice how you fight** (the game doesn't say until the end): not firing first in Brzezie, and the handshake. It's kept
  (`Profile.data["1648_fair"]`) for the phases where it matters (phase 5, and again in 2032).

## Tactics from the ground (PHASE-2.md)
The bridge has no cover at all; the Tatars watch it from the low rise on the far side. In Brzezie the Cossacks hold the slope east of the church. On the
hill the ring sits on the flat top beside an old mound eight metres higher, and **whoever holds the mound sees into the ring**.

## Checking
- `tests/1648.sh` (about 2 minutes, alone): the computer player plays the three stages at once (`tests/play_1648.gd`): it buys a musket, crosses
  the bridge, walks with the procession without firing first, holds the ring, takes the mound and shakes the colonel's hand. Each must say ALL GOOD.
- `tests/wifi1648.sh` (60 s): a friend joins 1648, buys a horn bow, shoots a Cossack, follows the host to the wagon fort and shakes the colonel's hand.
- `tests/shots.sh e_bridge,e_village,e_sutler,e_brzezie,e_altar,e_fort,e_fort_air --level=1648`: pictures.
- Building it again: `python3 -I tools/build_map.py --area=east` (80 s), or only the villages, from what that left in material/: `python3 -I tools/old_east.py` (5 s).

## Not yet
- The arboretum level (PHASE-2's level 2: the ravines, the hedge maze, the hunters' camp) and the springs of Obora.
- Placing the wagons of the tabor yourself; bees and the Bee Man; wreaths you can float yourself.
- The cottages are one shape in two sizes. A manor house in Brzezie, a wooden church before the brick one, and fences would help. (Sweep wells,
  haystacks and wayside shrines are in, near where it's played.)
