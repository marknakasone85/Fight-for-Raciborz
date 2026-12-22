# The Fall: phase 0, Racibórz today (as built)

The opening of the story, played in today's real town, one Wednesday night in late March (2027 in the code). Phase 0 in `PHASE-0.md`.
**(asked)** = the owner's idea; *(filled in)* = decided while building, to be reviewed. Most of it is *(filled in)* from PHASE-0.md.

## How it plays
Four stages, then bread and salt, then the chest in the castle well. *(filled in: PHASE-0.md planned two levels for this; they're built as one level of
four stages, so the first thing you play has the whole arc, from the train to the flag.)* Uncle's allotment (PHASE-0.md's level 3) isn't built yet.

| Stage | When | What happens | The win |
|---|---|---|---|
| **1. The last train** | dusk, in sleet | A long train stands at the real platform, too full. The driver: there's no more line. Six crates on the platform and a handcart with room for three: flour, seed potatoes, medicine, ammunition, a radio, blankets. The President's last broadcast turns to static. A drone hums over, the lights of the town go out, the tracks to the south are hit and burn. A priest with a storm lantern leads everybody to the Church of the Assumption (real, its west door). You have no weapon. | A wounded soldier at the church door gives you his VIS 100: *"I can't stand up. You can."* |
| **2. The road from the east** | dusk | Ul. Bosacka, where it goes under the railway. Sandbags, four soldiers of the rear guard, a soldier who stays and gives you his Grot. People come in from the east in twos and threes and go on to the bridge. A patrol on foot, then a scout car with men behind it. Then: fall back, and carry two wounded soldiers to the ambulance; carrying, you can't shoot or run. | Both wounded in the ambulance |
| **3. The Zamkowy bridge** | night | Engineers have orders to blow the bridge (in 1945 the retreating army really did blow it up). An old woman stands in the middle: *"Not again."* Four charges to take off, five seconds each, while soldiers come along ul. Bosacka. Then the car and the rest of them. | The bridge stands; somebody lights the castle's windows |
| **4. The castle gate** | the last hours of the night | A barricade in the gate's mouth (a car on its roof and sandbags you can shoot over), sandbags across the open south side of the yard. The captain: *"I've lost six cities."* The UKM-2000 for everybody, the armoury (barbed wire, petrol bottles, tyre spikes, a police riot shield) and the kitchen. The legend of the 1241 arrow by the well. Then the probe: a squad, mortars with the car, and the last of them. | Dawn. A white tablecloth and a red banner go up on the gatehouse; the chapel bell rings and the town's churches answer one by one |
| **Bread and salt** | dawn | The tables in the yard, the lights come back on, the captain: *"Four hundred mouths. Food for five days. Who here can grow a potato?"* | The chest in the well: every age of the town is in it, and it points you to 1241 |

- **The enemy, so that you can tell them at once (asked):** three armies, each in its own colour with its flag on the arms, chest, back and helmet: Russians from the east first, then Germans at the bridge, then the EU as well at the castle (PHASE-0.md: four roads, a different flag on each). Faces covered; a scout car with the flag on its doors and a machine gun on a ring. They don't
  shoot at people walking away; they shoot at you, the rear guard and the soldiers.
- **Guns:** they shoot tracers. The farther you are, the more you run, and the more there is in front of you, the more they miss. Sandbags and the barricade cover
  you below the shoulders. The scout car takes a lot: the hunter's rifle and the UKM go through it; the Grot does a third.
- **Today's weapons:** VIS 100 pistol, Grot rifle, the hunter's rifle (from Mr Wawrzyniec on ul. Bosacka), a fire axe, the UKM-2000. Helmet, plate vest,
  riot shield. Food: bread, żurek, kabanosy, tea with lemon, first-aid kits.
- **Rage (asked):** seeing one of ours fall, or a mortar land near you, fills the rage bar; at full rage you hit half as hard again. It drains after a while.
- **Blood (asked):** hits bleed, the fallen leave a pool, and a blast blows people apart. *Blood* on the first screen switches it off.
- **Polski or English (asked):** chosen on the first screen; Polish is the main language. The menu, this level, 1241 and every weapon are in Polish (386 lines); `tests/words.gd` checks them.
- **With friends on Wi-Fi:** as in 1241. A friend who joins late gets the weapons the others have by then.

## Uncle's allotment (the second level of phase 0)
Holy Thursday, the next morning, by day. `scripts/level_allotment.gd`; in the menu as its own level.

| Stage | What happens | The win |
|---|---|---|
| **1. Across the town** | Out of the castle's gate with the handcart and your neighbour pushing it: over the Zamkowy bridge, across the Rynek (the column of Our Lady, an open shop with a jar by the till), down ul. Bema past the old hospital (a light moves in a window: *not today*), through Park Roth, to the allotments off ul. Ogrodowa. About 1.6 km of real streets. A scout car goes round on the way: if it sees you, it comes, with two soldiers. | The gardens |
| **2. The huts** | Eight soldiers going hut to hut. Until they know you're there they keep looting; once they do, four more come up the road. Then the neighbours come out from under their beds. Uncle's hut (a stove, a water butt, a brick oven, last year's honey); dig the first bed (stay with it), plant the seed potatoes if they came on the handcart (or Mrs Jadwiga gives you hers), cook the first kluski and bake a loaf. | A home; then the bells of Holy Thursday, and somebody standing in the river |

- **The handcart remembers:** what you loaded on the last train comes with you; no flour or no potatoes means asking the neighbours.
- **The allotments** are the real gardens off ul. Ogrodowa (the map's huts), not anybody's own plot.
- The end opens 1241 in the menu: the figure in the river is phase 1's first utopek.

## Choices to review
- **The year in the code is 2027**, next March: the game was started in December 2026.
- **Names:** Sergeant Kowalczyk, Mr Wawrzyniec the hunter; Captain Sowa of the castle, Lieutenant Rak the engineer, Doctor Lis in the chapel, Mr Zenek next door (`scripts/data/cast.gd`).
- **The handcart's three things** all matter the next morning (level_allotment.gd): medicine is two bandages each, blankets three teas each, with the ammunition a corporal comes along,
  the radio warns you before the reinforcements; flour and seed potatoes save asking the neighbours.
- **The President** is a voice and a line of text, never named.
- **Difficulty:** the computer player wins every stage on normal; stages 3 and 4 are quicker than 1241's. A person who stands still in the open goes down.
- **The station building** is the long 1979 one beside the platform; it was pulled down in 2022 and the new one isn't in.

## Not done yet
- The child you carry, the four people, and placing the barricades yourself (they stand ready).
- In Uncle's allotment: the bread taken back to the castle (bread and salt is at the end of the Fall instead), a dog.
- A drivable armed car (the Honker with a machine gun) and the drones that drop things.
- Cut-scenes (asked) are short: one or two camera flights over the real town before each stage and at the end, with a few lines of history. More to come: the key people, the buildings close up, voices.
- Nobody has played it with a mouse and keyboard yet: the tests use a computer player (`tests/fall.sh`).
