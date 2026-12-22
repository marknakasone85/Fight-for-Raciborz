# Phase 2: The Wild Fields

> **This phase is moving to its own time: 1648 (asked).** The places, levels, people and celebration below stay. The weapons, vehicles and enemies change to the ones in `ERAS.md`.
> **The first 1648 level is built (22 December 2026): `LEVEL-1648.md`.** The bridge with Tatar lookouts instead of drones, Corpus Christi in Brzezie, the wagon
> fort on the hill above Brzezie, and St John's Night. The rest of this page is the older modern-war plan, still to be turned into 1648.

> **The map has to grow first (asked: many strategic places are outside the city limits).** *(filled in, 22 December 2026)* The county's buildings and
> topographic data are already in `material/`; only the ground heights stop about 2 km east of the Rynek. Where things are, in game metres (x east, z south of
> the Rynek): Obora and the arboretum x 2645 z 40; Brzezie x 3000 z 2179; the Widok hill x 4565 z 2874; Markowice x 3728 z -2241; Ocice x -2962 z 682.
> The plan: a second map book, `data/east.bin`, made by `tools/build_map.py --area=east`, centred about x 2800 z 1200 and 4 km across (x 800..4800,
> z -800..3200); phase 2's levels load it instead of the centre. *(Built 22 December: `data/east.bin`; its metres count from its own middle, x 2800 z 1200 of
> the town's, so Brzezie's church is at 403, 807 there. Walk round it from the first screen.)* It needs four more 1 m height
> sheets (NMT, 2024) from opendata.geoportal.gov.pl: M-34-61-D-a-3-3 (Obora), M-34-61-D-a-3-4, M-34-61-D-c-1-1 (Brzezie) and M-34-61-D-c-1-2 (Widok),
> about 37 MB each. Then 1648's look for it: villages where Brzezie's and Obora's old cores are, fields, the forest, and the wagon fort.
>
> **Reading the ground like a commander (asked: the maps are for understanding Racibórz's military tactics).** *(filled in)* With real 1 m heights the
> fights follow the land: **the Widok hill over Brzezie sees everything** (whoever holds it holds the fields; that's why the drones are flown from there);
> **the Oder's bends and the Ulga canal are obstacles** with few crossings (the canal's one long bridge, 2.2 km from the castle, has no cover); **railway
> embankments, field edges, orchards and woods are cover and the ways in**. Enemies take the high ground first and come by the real approaches, down the
> hollows and along the embankments, instead of walking straight at you; the paths and the computer's choices are worked out from the heights
> (`tools/build_map.py` can mark the high points, the dead ground each one can't see, and the crossings).

Eight weeks after Easter, from Corpus Christi (27 May) to St John's Night (23 June). The town is alive, hungry, and being watched. The first army comes
from the east. History's echo is **1648, the Cossack uprising**, when the open country to the east belonged to whoever moved fastest.

Everything here is *(filled in)* unless it says **(asked)**. "Real" means it's true of the actual town.

**What this phase is for:** a completely different fight from the zombies. Then it was darkness and crowds; now it's sunshine, open fields and an enemy who sees you first. It's
also where you meet the people who'll be your allies in phase 5, without knowing it.

**How it's played (asked: a few levels, 2 to 4 stages each, ending in a victory and a celebration)**

| Level | Stages | You learn | The win |
|---|---|---|---|
| **1. Eyes in the Sky** | the Ulga canal · the canal allotments · the Brzezie fields | hiding from drones, then hunting them | the drones are down, the farmers are with you |
| **2. The Maze** | the arboretum · the hedge maze · the hunters' camp | mines, ambushes, the sabre | the forest is yours, and its food |
| **3. The Springs of Obora** | the forest road · the wagon fort · the springs | building a fort out of farm trailers | clean water, and honey |
| **Celebration** | *St John's Night* on the Oder | | wreaths and candles on the river |

Each stage is meant to last about 10 minutes.

## The enemy: the Ukrainian battalion
About three hundred tired, clever, experienced soldiers in the eastern woods, under **Major Olena Savchuk** (made up). They've been told Racibórz is held by bandits who are spreading the sickness.

| | What they do | What to do |
|---|---|---|
| **The Eye** | A small drone, high up. Does nothing but look. **If it sees you for five seconds, something else comes** | Trees, roofs, smoke, mist. Move when the humming stops: batteries last about 12 minutes |
| **The Wasp** | Comes for you once the Eye has seen you | A shotgun, a net, a doorway |
| **The mine-layers** | You never see them, only the path that looks a bit too tidy | Eyes on the ground, throw a stone, follow the animals |
| **The ambush** | Four people, two sides of a track, gone in a minute | Don't chase. Go round |

**They fight fair.** They don't shoot at people carrying the wounded, and they don't touch the church. If you fight the same way, they notice. The game keeps count without telling you.

---

## Level 1: Eyes in the Sky
**You see:** green barley, larks, a wide canal with grass banks. Far too much sky.

**What happens**
1. **Stage 1, the Ulga canal.** Two farm carts went out for milk and didn't come back. The road east crosses the canal on one long bridge, 2.2 km from the castle (real), with no cover at all. You learn
   about the Eye the hard way.
2. **Stage 2, the canal allotments.** A garden colony on the bank (real) turns out to be full of people who know things. A retired teacher has worked out the drones' timetable
   on the back of a seed packet. **The children fly kites with fishing line**, and the first Wasp comes down in a plum tree. Football nets go up over the lanes.
3. **Stage 3, the Brzezie fields.** The drones are flown from the hill called Widok, "the View" (real), above the village. Today is Corpus Christi, and the villagers are walking their procession through the
   fields to four altars, as every year, with the drones hanging over their heads. *"We're not stopping for a mosquito."* You go up the hill under the singing. **Neither side fires a shot until the last hymn
   ends.** Then it's fast and close, up through the orchard to the villa on top.

**Weapons:** a shotgun at last makes sense. Nets, kites, smoke from wet straw.

**The church:** **Sts Matthew and Matthias, Brzezie**, built 1904-1906 (real), up on its hill. Sister Dulcissima, whom the town still prays to, is buried beside it (real). The farmers meet here and decide to
throw in their lot with the town.

**The choice:** the drone pilot at the villa is nineteen and hurt. Carry him down to your doctor, or leave him for his own people to find?

**The win:** the sky's empty. The bells of Brzezie ring, and people come out into the fields and simply stand up straight.

---

## Level 2: The Maze
**You see:** beech and oak, deep ravines, light coming down in stripes. Oaks four metres round (real). It's beautiful, and somebody's hidden something under every other leaf.

**What happens**
1. **Stage 1, the arboretum.** A hundred and fifty hectares of steep forest (real). The paths are mined, the ravines aren't. The animals from the **mini zoo** (real) have been let out, and they know where it's safe:
   follow the deer. One goat watches you the whole way, as though it has plans. *(For anyone who's played Goat War Front.)*
2. **Stage 2, the hedge maze** (real), in fog, at dawn. Your guns give you away, theirs do too, and nobody can see more than three metres. **This is where you pick up the sabre**, off the wall of the forest
   restaurant. Quiet, quick, corner by corner. The Eye can't see through fog, but it'll lift in ten minutes.
3. **Stage 3, the hunters' camp** by the Cienisty pond, "the Shady Pond" (real). The missing farmers are held here with six local hunters. Get them out, and when it goes wrong, **leave by the toboggan run** (real).

**Weapons:** **the sabre (*szabla*)**, this phase's weapon from its own time **(asked)**. The hunters bring good rifles and better eyes.

**Respect:** there's an early medieval burial ground in this forest (real). It's marked, it's quiet, and neither army goes in.

**A friend:** a drone nobody recognises lands on the restaurant terrace. You very nearly shoot it. It's carrying a radio, antibiotics and a note in bad Polish: the Americans, trying.

**The win:** the forest is yours. Dried mushrooms from the hunters' loft, the first blueberries, wood for the ovens, and six people who never miss.

---

## Level 3: The Springs of Obora
**You see:** a forest road at midday, lime trees in flower, and a hum. This time it's bees.

**What happens**
1. **Stage 1, the forest road.** The town's boiled river water is making people ill again. The clean springs are up here. For centuries a wooden pipe carried this water to the castle brewery (real). You bring tractors, trailers,
   pipe and forty volunteers up a road the battalion watches.
2. **Stage 2, the wagon fort.** They close the road at both ends with armoured cars. The farmers know what to do: trailers in a ring, wheels chained, straw bales in the gaps. A wagon fort, a *tabor*. It was the **Cossacks' own trick** in
   1648, and over the radio you hear the Major laugh: *"That's ours!"* Hold it from noon to dusk.
3. **Stage 3, the springs.** Your last push uphill in the dark. **The Bee Man** lives up there, eighty, deaf to everybody's war, with forty hives. He'll help whoever wipes their feet. A hive thrown into the right dugout settles the matter without a
   shot.
4. **The parley.** At first light the Major walks down alone with her hands open. She wants her wounded back. You want your farmers' boy back. You show her the crates from the old hospital, with four languages on them, one of them hers. She didn't know.
   She reads the label twice. **Do you shake hands?**

**The win:** the battalion leaves the forest in good order and goes back to Markowice. The water runs. On the gatepost they've left a radio frequency, written in pencil.

---

## The celebration (asked): St John's Night
23 June, the shortest night, on the banks of the Oder below the castle. Bonfires. Girls and boys and grandmothers float **wreaths of flowers with a candle in each** down the river that tried to drown them at Easter (a real and very old custom).

- *Pierogi z kapustą i grzybami*, and *z jagodami* with cream. Bread with new honey. **The first beer** from Obora water: the brewery ferments it in open tanks in about ten days (real).
- The bell-ringer rings Brzezie, then the castle, then everybody.
- The President speaks on the new radio. He's been told the menu. He says he's jealous.
- Late on, somebody points across the water. Far away on the eastern bank, **other candles are floating.** It's the same night there, with the same wreaths. Nobody says anything for a while.

**It ends with:** the fires burning down, and from the south, in Studzienna, one flat bang. A door.

*Phase 3.*

---

## What carries over
- **The Major, and whether you shook hands.** The pilot, and whether you carried him. How you treated prisoners. Together they decide who stands with you in phase 5, and again in phase 9.
- **Kites and nets** for every drone from now on. **The sabre. The wagon fort.**
- **Hunters**: a lookout who warns you before raids. **The Bee Man**: honey, mead, and hives to throw.
- **Farmland at Brzezie** and clean water: fewer sick, more food, and something worth stealing.

## What has to be built for it
- **The eastern map**: the Ulga canal and its bridge, the canal allotments, the arboretum with its ravines, maze, zoo and ponds, and the road to Brzezie. Real heights matter most here: the canal is at 183 m and Brzezie at 239 m.
- **Drones that look, call and strike**, and things to hide under. New work, and the heart of the phase, so it should be tried out early.
- Mines and tidy paths, fog that lifts, a wagon fort that you place yourself, bees, a toboggan run.
- By hand: the Brzezie church, the villa on Widok, the hedge maze, the forest restaurant.

## Photos that would help most here
The hedge maze from inside · the mini zoo and the Enchanted Garden · the ponds and ravines · any spring in Obora · the church in Brzezie and the view from Widok · the Ulga canal bridge.

## To check
- Is the toboggan run still there, and is the maze still open? You may know.
- Sister Dulcissima's proper title: the tourist site and Wikipedia give different ones.
