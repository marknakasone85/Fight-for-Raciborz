# 1241: the Mongols at the gate (as built)

The first real level. Phase 1 in `ERAS.md`, played in its own year, in the snow. **(asked)** = the owner's idea; *(filled in)* = decided while the
owner was out, to be reviewed. Nearly everything below is *(filled in)*.

## How it plays
Four stages, each a few minutes, then a feast. You can stop after any stage: the first screen lets you start again from the furthest one you've reached.

| Stage | When | What happens | The win |
|---|---|---|---|
| **1. The market** | a grey January day | 40 gold złoty and a woodcutter's axe. Shop at the smith (ul. Długa corner), Lasota the hunter, the market women, Ofka the healer by St James's. Then the horn: riders from the west gate, then the south, then the east, with archers and a man in iron | the market held: +15 |
| **2. The bridge** | dusk | Fourteen townspeople walk from the Rynek down ul. Odrzańska, over the wooden bridge, to the castle. Raiders come from behind; at the bridge the drowned (*utopki*) climb out of the river **(asked: utopki in every era)** | everybody in, the gate shut: +10, and +1 for each person saved |
| **3. The gate** | night | 38 s to get ready (the castle armoury and kitchen; everyone gets a bow). Then three attacks on the gate: archers, a ram pushed by raiders, then riders and the drowned together. Two bowmen stand with you on the platforms | the gate held: +20 |
| **4. The arrow** | the last hour of the night | The leader in the red plume sits his horse out of reach. Lasota tells the story of the well; down the well is the old duke's crossbow and three bolts. Ring the chapel bell: he rides in to see who rings. One shot | the castle holds: +40, dawn, every bell |
| **The feast** | dawn | Long tables in the castle yard, bread, cheese, honey, beer, the Silesian eagle on the banners, people cheering, a dance tune | "What's true", and your gold in the well |

- **The crossbow is the phase's weapon from its own time (asked).** Only it can kill the leader, and only yours: your own bowmen can't steal the moment.
- **Polish arms:** the castle guard's shield and banners carry the gold Silesian eagle on blue *(filled in: the Piast dukes of Opole and Racibórz used it)*.
- **Weapons:** axe, sword, spear, mace (goes through armour), hunting bow, crossbow. Armour: kettle hat (-14%), mail (-38%), shield with the eagle (hold the right button: -88% from in front).
- **Food and hunger (asked: survival):** a food bar drains as you go (faster running, slower riding). Fed, you heal on your own (to 50 health, to 70 when full); hungry,
  you don't; starving, you can't run and slowly weaken. Bread fills you, cheese and honey heal more, beer gives a minute of courage, the healer's herbs heal
  without filling. R eats whatever does most good. No potatoes: it's 1241.
- **Traps (asked):** *iron garlic* (caltrops: hurt, slow, and throw riders), a *stake fence* (sharp stakes: they must go round or hack through it), and a
  *pot of burning pitch* to throw. Bought from the smith and the castle armoury; G sets one, T picks another.
- **Horses and a wagon (asked: horses, then wagons, then motor vehicles):** the captain's horses wait in the market and the castle yard, and riders who fall
  leave theirs. Ride (F), gallop (Shift), fight from the saddle; a spear at the gallop hits 60% harder, and the horse itself rides raiders down. In stage 2 a
  wagon waits on ul. Odrzańska: drive it, and up to four townspeople climb in the back and ride to the castle.
- **Easy, normal, hard:** chosen on the first screen. Easy is for younger players: blows land 40% softer and fewer come.
- **Going down:** twice in a stage the captain hauls you up; the third time the stage starts again. With friends, you're helped up after nine seconds.
- **With friends on Wi-Fi:** up to four. The host runs the battle; waves grow by 55% for each extra player. Each player has their own gold, weapons and food.

## The town in 1241
Built by `tools/old_town.py` into `data/1241.bin`. Wooden houses (log or timber-and-daub, thatch or shingles) stand where houses stand today, split into narrow plots with their
gables to the street, and more along every old street; outside, a few farms along the roads, fields and woods. A palisade runs round the town (an oval
through ul. Podwale and the prison tower) with gates at ul. Długa, ul. Nowa, the river and the east road; another round the castle, with a yard and two
platforms behind its gate. The churches (St James's, the Assumption, the Holy Spirit) and the castle are the real ones, so the town stays recognisable,
although in 1241 they'd have been smaller or wooden *(filled in)*.

## Choices to review
- **Snow, January:** the castle really did hold in January 1241. Snow gives the period its own look and hides the modern ground.
- **Names:** the captain has no name; Bolko the smith, Lasota the hunter (from the legend), Ofka the healer, the old woman on the bridge (from ERAS.md's "same faces").
- **The leader** isn't named and isn't a real person. The legend is told as a legend.
- **The utopki** come up at the bridge in stage 2 and up the hill in stage 3, and stop when the bell rings.
- **Difficulty:** tuned so the computer player wins each stage on normal with 30-70% health left. A careful person should manage; a reckless one goes down.
- **The town wall line** is a guess (the real 13th-century line was close to today's ul. Podwale).
- **Blood:** 1241 was built before the owner asked for blood (the game is for adults and teenagers); hits throw up snow and bits of cloth. With the Blood setting on, hits now bleed too.

## Not done yet
- Voices: everybody speaks in words on the screen.
- There are no boats yet (ERAS.md lists a boat for this phase), and no siege tower: the ram is the one machine.
- The houses are copies of a few shapes; there's no church interior, and the well has no inside: going down is a line of text.
- Nobody has played it with a mouse and keyboard yet: the tests use a computer player (`tests/level.sh`).
