# The hedge maze in the wood: July 1648 (phase 2, second half)

The owner asked for the arboretum and its hedge maze. It is in the game twice: today, on the "East of town" walk, and in this level, which comes after "The Wild Fields".
`scripts/level_maze.gd` (told as a list: `scripts/level_story.gd`), `scripts/arboretum.gd` (/root/Town/Arboretum, on the eastern map in every age).

## What's real
- The **Arboretum Bramy Morawskiej** in the Obora wood: its outline, ponds, paths, clearings and heights come from the map files. The pond at (465, -1699) is taken to be the Shady Pond (Staw Cienisty) *(filled in: the map doesn't name it)*.
- It does have a hedge maze with a viewing platform. The listed point is about 100 m beyond the edge of our map, so **ours stands in the garden clearing next to it**, and its plan is made up.
- There was no maze in 1648; the level's ending says so. The toboggan run, the pens and their places are made up too. A photo from the owner would settle all of this.

## The four stages
1. **The wood.** Follow the deer round the riders, spring three snares, fight between the oaks (thick trunks stop bullets).
2. **The maze**, in the mist before sunrise. Four berry pickers are tied up in dead ends, four guards are somewhere inside. Climb the platform on the far side and the maze is drawn on your map (M). Then bring them out.
3. **The Shady Pond.** The guards, Captain Black Hryń in his black tent, and down the timber slide after the last of them.
4. **The springs.** The brook has stopped and the brewery's sent a boy. Up to the Bee Man at the top of the wood; he gives you **hives to throw** (G). The muskets in the hollow, clay out of three springs, then hold the wooden
   pipe while it fills. Props in `old_town.gd` `prop()`: hives, spring, pipe; the thrown hive is a trap in `level.gd` ("hive"). The Bee Man, the springs and the pipe are PHASE-2.md's.

Feast: Our Lady of the Berries, 2 July.

## Today
"East of town", then the keys for the maze and the zoo. Signs, flower beds, two pens (deer, goats), and one goat that has got out. Step on at the top of the toboggan run by the zoo and you slide down it.

## Checking
`tests/story.sh maze`; `tests/slide.gd` (the toboggan run); `tests/shots.sh a_maze,a_tower,a_in,a_wood,a_run,a_zoo,a_air,a_pond --map=east`.
