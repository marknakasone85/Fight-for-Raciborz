# The leszy, the bies and the Wawel dragon (as built)

The third monster hunt, the rest of STORY.md's list of Polish monsters. `scripts/level_dragon.gd`, October 2026, in peace, on the eastern map; a list of steps (level_story.gd). *(filled in)*.

| Stage | When | What happens |
|---|---|---|
| **1. The lord of the forest** | dusk, the Obora forest | Three mushroom pickers have been walking in circles since noon. Bring them out, wolves at your heels. Then the leszy, by three fresh stumps. At a quarter of his strength he goes down on one knee: he isn't guarding the stumps, he's holding their hands. Plant three oaks, and he bows and goes. |
| **2. The bies** | midnight, a wayside shrine by the lake | Three heaps of salt round the shrine, so that he can't get away. He's never where you last saw him: a puff of smoke, and he's behind you. Then his sulphur. |
| **3. The dragon** | first light, the flooded gravel pits | Bullets bounce off him. Stuff three sheepskins with sulphur, put them out on the grass, and run sideways from his fire. He eats all three, he drinks the lake, his belly swells: shoot it, and he bursts. |

- **What's true:** the dragon under Wawel hill is in Master Wincenty's chronicle, about 1200, where the king's sons kill him with skins full of burning sulphur; the shoemaker's boy Skuba came later. The leszy and the bies are in the stories of all the Slavs.
- Bodies: `creature.gd` `_tree()`, `_devil()`, `_smok()` (the neck in six pieces, the tail in ten, the belly by itself so that it can swell), `breathe()`, `swell()`, `burst()`.
  Thinking: fighter.gd `_vanish()` (the bies), `_flames()` (six breaths in a narrow cone; he turns slowly while they last), "how": "fire"; the level's `lure()` and its own steps "eat" and "drink".
  Things that come and go: era_wilds.gd `thing(name, i, on)`: "sheep", "sapling", "sack".
- Pictures: `--test=closeup --only=beasts,dragon`, `--test=flames`, `--test=hunted --hud --level=dragon --stage=3 --step=2 --at=-15,-5`.
