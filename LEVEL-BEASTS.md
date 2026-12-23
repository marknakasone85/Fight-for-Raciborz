# The beasts: the moth man, Bigfoot and Baba Jaga (as built)

The second monster hunt **(asked: "monster hunts all over the area": a moth man at the bridge on the canal, a sasquatch in the forest, bears, witches)**. `scripts/level_beasts.gd`, October 2026, in peace, on the
eastern map; a list of steps (level_story.gd). *(filled in)* unless marked.

| Stage | When | What happens |
|---|---|---|
| **1. The moth man** | after midnight, the long bridge over the Ulga canal | Light the four lamps: a lit lamp calls him, and while he goes round it you can shoot. He dives. At a quarter of his strength he's had enough, and Grandmother Ela sees what he keeps looking at: three loose bolts. Tighten them before the school bus comes. |
| **2. The forest** | dusk, the Obora forest | Three footprints of 52 cm, a pack of wolves, an ordinary bear at the hives (worse), and Bigfoot at the clearing by the maze. When he's had enough he sits down: that isn't growling, it's his stomach. Give him the pot of pierogi. |
| **3. The bald hill** | midnight, the Widok hill | Tip over the witches' three pots, shoot them off their brooms, then Baba Jaga in her mortar, by her hut on a hen's legs. |

- **Not everything you hunt has to die:** the moth man came to warn, Bigfoot was hungry.
- **What's true:** the moth man was seen at Point Pleasant, West Virginia, in 1966 and 1967, until the Silver Bridge fell on 15 December 1967 (46 dead; one eyebar of its chain had cracked). The bald hill and Baba Jaga
  are old Polish and Slavic stories.
- Bodies and movement: `scripts/creature.gd` (mothman, bigfoot, bear, wolf, basilisk); witch, babajaga and skrzat are dressed people (folk.gd UNI, `broom()`, `mortar()`). Flying: fighter.gd `_swoop()`; `lure()` in the level.
  The era: `scripts/era_wilds.gd` (/root/Town/Wilds), props "lamp", "print", "cauldron", "hut", "stones", "hops".
- Pictures: `--test=closeup --only=beasts`, `--test=hunted --hud --level=beasts --stage=1 --step=2 --lit`.
- **Next hunts** (STORY.md): the leszy in the woods, the bies, and the Wawel dragon.
