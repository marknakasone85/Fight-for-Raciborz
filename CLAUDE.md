# The Fight for Racibórz: project guide

First-person, on foot, in the real town of Racibórz through the ages. Godot **4.8**. Started 2026-12-21.
Read `ERAS.md` first (it wins over the older pages), then `STORY.md`, `DESIGN.md` and `PHASE-0..6.md`. Lines marked **(asked)** are the
owner's; *(filled in)* are suggestions. History is loose on purpose; real places must stay recognisable.

## Where things are
- `tools/build_map.py`: material/*.zip (government 3D buildings and topographic data, not committed) -> `data/centre.bin`. Run `python3 -I tools/build_map.py`.
  Game metres: the Rynek is 0,0; x = east, z = south; y = metres above the sea minus 180. The map is 2.4 km across.
- **Map books:** `--area=east` (79 s) makes `data/east.bin`, 4 km across round Obora, Brzezie and the Widok hill, for phase 2: its metres count from its own middle,
  which is x 2800, z 1200 of the town's (head "origin"). `AREAS` and `SHEETS` in build_map.py; the town's hand-made parts (Park Roth, the castle yard, the
  prison wall, 1241) are only built for the centre. In the game `--map=east` (or cfg "map"): `town.map`, `town.places()` (EAST_PLACES); landmarks.gd
  builds only lamps and roofs there. Height sheets for it: M-34-61-D-a-3-3/-4, D-c-1-1/-2 in material/. Places in it: the Ulga canal ("Kanał Ulgi"),
  its long bridge (-504,-1258 to -283,-1221), Brzezie's church (403, 807), Widok (1777, 1689), the canal allotments (-520, 310).
- **Levels** share one engine, `scripts/level.gd` (fighters, guns and blows, shops, food, traps, riding, downs and getting up, rage, blood, every Wi-Fi
  message); each level extends it with its story and fills in GOODS, FOOD, SHOPS, STAGES and the hooks (`_stage`, `_story`, `_use`, `_offer`, `_home`...).
- **1648** (`LEVEL-1648.md`, phase 2): `scripts/level_1648.gd`, `scripts/era_1648.gd` (/root/Town/Era1648, extends old_town.gd), on the eastern map. `tools/old_east.py`
  (run by build_map.py --area=east, or alone from material/east_1648.pickle) makes `data/1648.bin`: cottages where today's village cores are, tracks, fields,
  woods, the church and the long bridge kept. town.gd `old_book` ("1241"/"1648"), `solid_picture()`; `ground_1648.gdshader`. Each stage sets its own
  paths up (`_set_area`). Fighters cossack, musketeer, tatar (mounted bow), ataman, hajduk; a fighter with meta "hold" keeps its post (a hilltop).
  `tests/1648.sh` (about 2 minutes, alone); `tests/wifi1648.sh` (60 s): a friend buys, shoots, follows to the wagon fort, shakes hands. `--lineup=1648` lines everybody up.
- **The hedge maze and the springs, July 1648** (`LEVEL-MAZE.md`, asked): `scripts/level_maze.gd` ("maze", after "1648" in STORY); `scripts/arboretum.gd` (/root/Town/Arboretum, whenever the map is "east", today too): the maze
  (`plan()`, `cell()`, `far_ends()`), the platform (go up: `known`, and the maze is on your map), the thick wood, the toboggan run (`run_line()`), today's signs and pens. Its `blocks` go into the paths. Deer and goats: folk.gd `beast()`, fighter.gd BEASTS.
- **1683, 1794, 1920, 1921, 1945, 1981** (`LEVELS-1683-1981.md`, phases 3 to 8): `scripts/level_story.gd` tells a level as a list of steps (read its top first); `level_<year>.gd` are the stories.
  Towns: `tools/later_towns.py` (run by build_map.py, or alone from material/centre_later.pickle) makes `data/1700.bin` (1683, 1794: town.gd `old_book`) and `data/1920.bin` (1920 to 1945: `house_book`,
  only what differs from centre.bin). `era_1700.gd`, `era_1900.gd` (/root/Town/WarTown); `prop()`. People: folk.gd `UNI`, fighter.gd WHEELS/SOFT/HORSEMEN/QUIET. Story order: level.gd `STORY`, `_go_on()`.
  `tests/story.sh [years] [--chatty]`, ONLY=2 (all 18 stages in under a minute); `tests/wifistory.sh` (alone). The owner's play-through guide: `TESTING.md`.
- **Haiti, 1802 to 1804** (`LEVEL-HAITI.md`, side quest, asked): `tools/haiti.py` -> `data/haiti.bin` (made up; the level's own map, `town.map` "haiti"), `scripts/era_haiti.gd` (/root/Town/EraHaiti), `level_haiti.gd`. You never fight Haitians in it.
- **Volhynia, July 1943** (`LEVEL-1943.md`, asked): `tools/volhynia.py` -> `data/volhynia.bin` (made up; `town.map` "volhynia"), `scripts/era_volhynia.gd`, `level_1943.gd`. Told with care: the killing is
  never shown, you win by bringing people out, the enemy is a band and not a nation, and Petro, a Ukrainian, helps. Keep it so.
- **June 1983** (`LEVEL-1983.md`, asked): `level_1983.gd`, John Paul II (kind "pope": nobody goes for him), the helicopter. No blood, like 1981.
- **GROM, 1994 to 2013** (`LEVEL-GROM.md`, asked, after "1983" in STORY): `tools/grom.py` -> `data/grom.bin` (made up; `town.map` "grom", year 2003), `scripts/era_grom.gd`, `level_grom.gd`: Haiti, Slavonia, the Gulf, Afghanistan, four corners of one map. The enemy is never a nation or a faith. In an era's build() finish
  what you've drawn before calling `flag()` or `_fire()`: they start a new mesh.
- The note before the first screen (`menu.gd` `_note()`, asked): it's a game, loosely based on history. `--no-note` leaves it out.
- A level with its own map: `OLD_BOOKS` names it after the map, so `town.old` is `town.head`; see "haiti" and "volhynia" in town.gd for the eight places that need to know.
- **2032** (`LEVEL-2032.md`, phase 9): `scripts/level_pocket.gd`; war_town.gd's camp(), ruin()/rebuild() and table_at(). Fighters drone (flies:
  fighter `_hover`), robot, hero (fists, wings), leader, ally (American, British, Japanese by id % 3). Karol Nawrocki (Poland's President in 2032) and Dominik Tarczyński (the UK's PM in 2032) are named with the owner's OK.
  `town.gd` LEVELS: name -> [year, script] ("fall", "allotment", "1241", "1648", "pocket"); `--level=allotment` (or just `--year=`, for its first level);
  `net.gd` `_clean_cfg` lets the names and years through.
- **The Fall, 2027** (`LEVEL-FALL.md`, phase 0): `scripts/level_fall.gd`, and `scripts/war_town.gd` (/root/Town/WarTown, extends old_town.gd) for the town at
  war: the train, sandbags, the castle's barricade, the bridge charges, smoke, sleet, the lights going out, the flag. Paths cover x -80..1160, z -580..300 at 2 m,
  from today's footprints (pic3) and the parked cars. `--year=2027 --stage=N`.
- **Polish first, English optional** (asked): `scripts/data/words.gd` (PL table; `Words.of(s)` at display time, patterns with %d/%s; fixed labels by
  TranslationServer). Write new lines in English and add their Polish there. `Profile.data["lang"]`, `--lang=en`.
  `tests/game.pl 30 --headless --path . -- --test=words --year=2027 --nolevel` checks the lines with numbers or names in them.
- **1241** (`LEVEL-1241.md`): `tools/old_town.py` (called by build_map.py) makes `data/1241.bin`: wooden houses, palisades, tracks, where you can walk. `scripts/old_town.gd` builds
  it in the game (gate, platforms, stalls, fires, snow, `set_hour`). `level_1241.gd` (/root/Town/Level) is the 1241 story;
  `fighter.gd` is everyone the computer moves, `folk.gd` their bodies and horses, `paths.gd` the way round things (AStarGrid2D, 1.5 m; long trips go corner to corner of
  the main road), `level_hud.gd` the screen. Sounds are made in code: `autoload/sfx.gd`, `scripts/audio/sounds_1241.gd` (blocks in `synth.gd`, from Fog Apocalypse).
  `town.year` is 0 for today, 1241 for the level; `--year=1241 --stage=N --difficulty=easy` starts there.
- Riding and driving: `walker.ride` ("", horse, cart, car) and `mount_up`/`get_off`; others see it through the sixth number in Together's moves
  (`riding_code`). Waiting horses and wagons are fighters of kind horse/cart; today's parked cars are `street.parked` (`take`, `leave`, `car_model`).
- `scripts/town.gd` builds everything from that file; `PLACES` = keys 1-9. `walker.gd` = you, `arms.gd` = weapons (`LIST`) and their models, `dummy.gd`, `hud.gd`.
- `BYHAND` in build_map.py: colours, roofs, parapets and styles for single buildings (by characters 9-12 of their number). `scripts/landmarks.gd`: gatehouse, gallery, well, gateway, sundial,
  lamps, benches, fountains. `scripts/grass.gd`: grass near you.
- `scripts/street.gd`: things of today (parked cars, crossings, street names, bus stops), all under /root/Town/Street, so a level in another age can leave them out. Their places come from build_map.py.
- Heights: `material/*.asc` (1 m, not committed), lowered 0.40 m to match the buildings.
- `shaders/walls.gdshader` draws every window and door from the wall's size and the kind of building; `ground.gdshader` draws the ground from three painted pictures.
- Borrowed from Goat War Front and Hold the Line (don't change those games from here): `scripts/battle/look.gd`, `props_trees.gd`, `shaders/foliage_*`, `sky_*`, `water_*`, `terrain_ground`.

- **What to do and how** (asked: "the instructions should be clear"): `scripts/hud.gd` has the list of keys (H; `Profile.data["keys"]`), what F does here (`prompt()`), and the menu (Esc or Tab; alone, the game stops: `get_tree().paused`).
  `scripts/pages.gd` = the pages, for the first screen and the menu alike: `mission()`, `how()`, `settings()`; `scripts/data/briefs.gd` = what each level is about (a new level needs one). `scripts/keys.gd` draws keys and mouse buttons;
  `scripts/weapon_bar.gd` the weapons (pictures made from the models; 1-9 choose outside a shop). level_hud.gd `_look_round()`: a stage begins with you facing the goal. `tests/keys.gd` presses them all; `--test=words` also
  checks that every level's goods, shops, stages and briefing have their Polish; `tests/icons.gd` a sheet of all weapons; `tests/look.gd` (`--face`) seven pictures of a level, with a shop and the mission page.
- **The screen** (asked): `scripts/minimap.gd` (M: bigger), `level_hud.gd` `targets()` (where to go: the map, the diamonds and the pillars of light all use it), `scripts/shot.gd` (every bullet you see: `Shot.fire`).
  `tests/keys.gd` presses W A S D and the arrows; `tests/look.gd` (needs `--hud`) takes pictures of what a player sees.

- **The Rynek since autumn 2026** (asked): `scripts/rynek.gd` (/root/Town/Rynek, `town.new_rynek()`: today, 2027, 2032): sandstone oval and dark bands (`ground.gdshader` "rynek"), 18 plane trees ("young" in
  props_trees.gd), two 11.5 m seats, flower beds, umbrellas. Its `blocks()` go into the paths (war_town.gd). In 2032 the southern seat is gone: the feast's table stands there. No fountain found in any source.
- **Going inside** (asked): `scripts/rooms.gd` (/root/Town/Rooms, centre map): both main churches, six shops on the west side of the Rynek; `cut()` makes the doorways in the walls' mesh and collision. `tests/rooms.gd`.
- **The castle's chapel of St Thomas** (asked: the owner sent the castle's page): `scripts/chapel.gd`, built with rooms.gd's blocks (`r`): the front (brick doorway, two tall windows, the round one, the turret), a door you go in by, and the inside, from looking at photographs; the altar's end is a guess.
  Not in 1241. `inside()` calls it "church_thomas". Pictures `ch_front`, `ch_in`, `ch_back`...; `tests/lookroof.gd --box=` prints the map's own corners, for building onto a real house.
- **Which churches when** (asked: "in the past it was just at the city centre"): St John's in Ostróg is from 1856-66, St Nicholas in Stara Wieś from 1901-02, the Sacred Heart (round, ul. Warszawska) from 1934-35. `LATER` in old_town.py keeps the first two out of 1241.bin and 1700.bin
  (a small wooden church in Ostróg instead); "later" in 1920.bin's head is the Sacred Heart, left out before 1935 (town.gd `_not_yet()`). Both files come out of material/centre_later.pickle byte for byte the same, without building the whole map.
- **People that move and dress like people** (asked, 25 December 2026: "the way people look", after Goat War Front and the cryptid forest): `scripts/limbs.gd` bends arms and legs (a hand or a foot is told where to be; `gait()`: the foot on the ground
  stays where it is), folk.gd `_pose()`, `_carry()` (both hands on the weapon; how each is carried: limbs.gd LONG, SHORT, POLE, BOWS; **a new weapon goes in there**), `ready_up()` (the gun to the shoulder), `low` (on one knee), `fall()` (four ways), `tip()` (the end of
  the barrel). Far away or behind you they move in fewer steps. An arm is two meshes ("arm", "fore"), a leg three ("thigh", "shin", "foot"). Clothes: folk.gd `_dress()`, `_sewn()`, `_pocket()`, `_collar()`; materials by alpha A_CAMO, A_PLAID, A_KNIT (bytes 253, 254, 252: exact);
  mud in UV.x, and UV.y says "this goes with the legs" (`_drape()`, the shader's `knees`: long coats). `scripts/hair.gd` a hairline and locks. `scripts/hands.gd`: your own hands and sleeves (`dressed()`: by the age). Weapons: `weapon.gdshader`, arms.gd STUFF, `bevelled()`.
  Until then folk.gdshader turned NORMAL round a second time, and half of everybody was lit from the inside: never do that where generate_normals() made them (walls and leaves bring their own normals: there it's right).
  Look: `tests/people.gd` (`--who=soldier:3:ru,today:1 --do=stand,walk,run,aim,kneel,shoot,strike,fall,sit,...`), `tests/hands.gd` (your hands on every weapon). `tests/crowdcost.gd`: 40 people cost about 1 ms.
- **Your money goes with you** (asked, 28 December 2026: "otherwise you're starting over with zero every time"): `scripts/purse.gd` (/root/Town/Level/Purse, on every computer): Profile "bank" is what you'd have if you stopped now (gold, and half the price of what you can't take along); at the feast a money changer's slip,
  in the next level `begin_with()`: all of it, never less than START_GOLD. Friends bring their own (`_c_hello(comes_with)`: NET_VERSION r23). Not in the team fights. What people paid with then: `scripts/data/coins.gd` (only what sources agree on). `tests/purse.sh` (30 s).
- **The people who live here** (asked, 29 December 2026: "more NPC around town during peace time and war, like groups of people just running away"): `scripts/townsfolk.gd` (/root/Town/Level/Townsfolk): every computer's own, only to look at: no bodies, no messages, nobody hits them (whoever matters to the story is a fighter).
  Groups sharing one way on paths.gd: "stroll", "talk", "leave" (LEAVING: towns at war: bundles, cases, a handcart), "flee" (`_scare()` when an enemy who isn't calm is within 105 m; new crowds out of side streets, past you, away from them). folk.gd states "carry", "push", "fear"; the sound "panic"; cries over their heads (CRIES).
  They turn up where you aren't looking, except as a stage begins. NOWHERE: 1943, Haiti, the woods, indoors, GROM, team fights. MANY by the picture; fewer when the frame rate drops (`_thin`). `--nofolk`. Today's free walk: street.gd: `_people()` by twos and threes on the pavements (`_pavement()`), `_standing_about()` rings and bus stops, `_at_tables()` the cafés.
  `tests/townsfolk.gd` (`--foe=raider`, `--pics --close` in a window), `tests/walkpeople.gd`, `tests/folkcost.gd`: 30 people: 2 ms of the processor, under 2 of the graphics card.
- **Machines, cars, carts, a train** (asked, 28 December 2026: "some of the other things still look kind of blocky", after Hold the Line): `scripts/machines.gd` (`make(kind, army)`, `move()`: wheels, tracks, iron legs, rotors; `burnt()`; OF: made while the town loads) with
  `scripts/battle/models_mats.gd` (MB, the mesh builder; one paint shader; CAMOS: each army's paint), `models_ground.gd`, `truck_model.gd`, all borrowed from Hold the Line (MIT, same owner). `scripts/cars.gd` + `shaders/car.gdshader`: parked cars (SHAPE: six kinds, 4,500 triangles, simpler ones inside; there are 2,000 of them, so count
  triangles), `one(k, colour)` for one alone. The 1921 armoured car is the Freikorps' (black, white, red), not the Reds'. `scripts/soft.gd`: every box() has its edges taken off; town.gd `_bar()` draws round bars. `tests/things.gd` photographs any of them, `tests/gpums.gd` what a frame costs from six fixed places (`--list`: the heaviest things; the screen may be asleep).
- **Things that went pitch black** (found 28 December 2026; in every version up to 0.9.18): particles sorted by how far away they are (`DRAW_ORDER_VIEW_DEPTH`) need a pool whose size is a power of two, or Godot 4.8 writes past its end, over 24 materials made in the same moment (effects.gd POOL_SIZE). `tests/blackmats.gd` (0 of 600), `tests/blackfinds.gd`.
- `tests/wayout.gd` (`--at="x,z;x,z"`): holds W in sixteen directions from a place a computer player got stuck: can a person get away, and what stops them. It found the toboggan run's side 80 cm above a slope (27 December 2026; it follows the ground now, `_toboggan()`).
- **What a "man" and a "woman" wear** goes by the year (folk.gd `in_year()`, `year` set by town.gd): from 1990 today's clothes, men of 1900 to 1989 "townsman".
- **Real heads** (asked, 27 December 2026: "the people in my cryptid forest have seen some improvements"): `scripts/heads.gd` (whose head who gets: `pick()`; OWN, WOMEN...), `shaders/head.gdshader` (blinks, talks, tints skin and hair, beard, moustache, mask, hair cut off under a hat),
  `art/heads` (18 heads, 11 MB, MakeHuman CC0), baked by `tools/heads.gd -- <cryptid-forest>`. One mesh, one picture, one draw. face.gd and hair.gd are for those who aren't people (heads.gd NOT) and `--old-heads`. folk.gd still makes hats and what hangs from a face. `_mouth()`: 1 talks, -1 eyes shut.
  MakeHuman's eyes have a clear shell over the iris: tools/heads.gd leaves it out (drawn solid it made black eyes, seen only from close by: look at `tests/oath.gd`'s pictures 4 and 5 after touching heads). Brows end at the hat's rim. 40 people: +0.1 ms, and made in half the time. No Mongolian men or Haitian women among them: they borrow. Bodies are still our own (next line).
- **Bodies that bend** (asked, 27 December 2026): folk.gdshader `bend`, `bend_at`: the cloth over an elbow, knee or shoulder goes round it in one piece (the forearm's mesh begins above the elbow, the shin's above the knee); folk.gd `_bends()` tells it how each half has turned (after `_pose()`, and for 3 s while falling).
  `_grown()` shapes the finished torso (narrower shoulders, chest, back, five builds), so clothes come along. `_rest`: weight on one leg. `--old-bodies`: as it was. Look: `tests/people.gd`; cost: `tests/posecost.gd`, `tests/headcost.gd` (40 people: +0.25 ms graphics, +0.1 ms processor).
- **Measuring on a busy Mac**: `tests/turns.gd` (each part of the picture) and `tests/headcost.gd` (heads) change one thing at a time, taking turns, drawn with `force_draw(false)`: it works with the screen asleep too. At 1920x1200: corner shade 2.7 ms, glow 1.2, edge smoothing 1.2, all shadows 3.3.
- **Fire, smoke, bullets and holes** (asked): `scripts/fx.gd` (`town.fx`, null without a window) on Goat War Front's `battle/effects.gd` and `fx_*` shaders: `shoot()` (Shot.fire calls it: flash, bullet, dust or sparks, a hole), `blast()`, `wreck()`, `cloud()` (level.gd `puff()`), `blood()`, `brass()`. Pools made
  once: no new nodes for a shot. People are on layer 3 so that holes and scorch marks don't stick to them. A friend's gun is heard and seen now (person.gd `_shot()`). `tests/fxshow.gd` photographs all of it; `tests/tone.gd` compares ways of turning light into colour.
- **The first screen's three campaigns** (asked: the monsters aren't history): `menu.gd` SIDES: the story (level.gd STORY), the monster quests (level.gd MONSTERS: hunt, beasts, dragon, brewery; one leads to the next, never into the story) and the team fight. Its picture: `tests/monsters_picture.gd`; `--menu-shot=... --side=monsters`.
- **Bullets and the netting** (the owner found it: up a tower your bullets stuck in the air, 0 of 129 hit anybody until 0.9.16): layer value 16 is only for walkers; arms.gd `_ray()` leaves it out (NETTING). `tests/towershot.gd` shoots at 90 places round every lookout.
- **Pages that fit** (25 December 2026: How to play had lost its last lines and its button off the bottom): `pages.gd` `fit()` makes a page that's too tall a little smaller. `tests/menupages.gd` looks at all of them, in both languages, in a window.
- **Cannon you fire yourself** (asked, 29 December 2026: "capture more cannon, then actually fire those cannon at enemy troops on the other side"): `scripts/battery.gd` (/root/Town/Level/Battery, every computer): view["guns"], put there by "ours" in a step of level_story.gd; F, look, left button; ball or grapeshot (SHOTS); the host decides who's hit
  (`_c_fire`, `_s_fired`: NET_VERSION r24). walker.gd `tied`: it says where you stand. 1794 stages 3 and 4 ("Across the river", BANK: the rise on the castle's side), Haiti stage 3. "mass" in a step: sixteen at a time. minimap.gd `_cannon()`: green, hollow until it's yours. `tests/cannon.gd` (a window: pictures); play_story.gd `_gunner()`; wifistory.sh: a friend fires one. Anything that waits in battery.gd goes by the game's own time (`ms()`): the tests run ten times as fast as a clock.
- **Bruno, the armoured train of 1921** (asked, 30 December 2026: "some of the places to press F, there is no train"): `scripts/bruno.gd` (/root/Town/WarTown/Bruno, `town.era.bruno`), models in machines.gd (bruno_gun, bruno_men, bruno_loco). S = where each car stands along TRAIN's line; the F places in level_1921.gd (HATCH, CAB, LINK, FRONT) are worked out from it
  with `beside()`: **move the one and you must move the other**. spotart.gd TRAIN: these spots draw nothing themselves, they tell the train (`work()`, `done()`). Its turrets are guns for battery.gd (a sixth number in "ours"). view["train"] = 1: it goes. `tests/brunolook.gd` (pictures), `tests/spoteye.gd` (every F place of a stage through your own eyes, with the words on: **look at these after moving a spot**; `--back`: from two steps away).
- **Real sounds everywhere** (asked, 29 December 2026: "add more real sounds"): the owner downloads (Pixabay, OpenGameArt), `tools/sounds.py` also reads loose files in material/sounds, `hold-the-line/` (cuts of that game's guns, steps, explosions) and `free-firearm/` (Mosin-Nagant, PPSh). Each is levelled to the
  loudness of the code-made one it replaced; `tests/soundlevels.gd` lists those that are still made in code. Beyond 75 m sfx.gd plays "<name>_far" if there is one. "triumph" (30 s) and "peal" (44 s) are for endings (show.gd, ages.gd), never a cheer in 1943 and 1981. A limiter on Master. Which gun sounds how: arms.gd `bang()`, level.gd (year, army).
  Pixabay's aren't MIT: they're mixed and cut here, and SOUNDS.md says so; a new sound needs its line there.
- **Wet streets, clouds' shadows** (29 December 2026): `ground.gdshader` "wet" (town.gd WET by season; `--dry-streets`), "clouds" (all three ground shaders; `town.cloudy()`; `--no-clouds`). Houses in the puddles (screen space reflections) only on Ultra: 13 % of a frame; puddles 4 %, clouds 3 %: `tests/wetcost.gd`, taking turns.
- Godot draws at most 4,096 things with `instance uniform`s unless project.godot says more ("Too many instances using shader instance variables"): 360 people went 867 over. It's four times that now; look for that line after adding people.
- The Wi-Fi tests' profiles bring no money with them (purse.gd `saved()`), or they'd count last time's gold.
- **Recorded sounds** (asked: crowds, swords, metal on metal, explosions): `data/sounds/` (wav, crowds mp3), made by `tools/sounds.py` out of the packs in material/sounds; `SOUNDS.md` says whose they are (CC0, the crowds CC BY 4.0: the credit is on the Settings page too).
  sounds_1241.gd RECORDED, WITH ("blast" plays "rubble" along with it). OpenGameArt, Kenney and BigSoundBank ask AI programs not to download: the owner does it. `tests/sound.gd` (without a level: a level's own horns get measured too).
- **Letters that went missing** (25 December 2026): reading a picture back from the graphics card (`ImageTexture.get_image()`) while a level loads lost letters being drawn for the first time, three cold starts out of seven. Keep the Image instead (effects_gen.gd `_finish()`, meta "im"). `tests/glyphs.gd`, `tests/towerpic.gd`.
- `tests/walkfrom.gd --pts="x,z>x,z"`: hold W where a computer player got stuck: is anything really in the way?
- **Pierogi** (asked: seen in the hand, eaten by crowds, larger than life): `scripts/pierogi.gd`; folk.gd `snack()`, arms.gd `bite()`, level.gd `_crowd()`, `_crowd_at()` (nowhere in 1943 and Haiti, on purpose). `tests/feast.gd` (a window).
- **Music and sounds**, all made in code: `scripts/audio/tunes.gd` (composed on a thread while you play), `music.gd`, `scripts/ambience.gd` (each age's own); tests `tunes`, `sound` (`--audio-driver Dummy --sound`).
- **Polish voices** (asked: `VOICES.md`): `scripts/audio/voices.gd` (`Sfx.voices`) says whatever the screen shows, if there's a recording: `data/voices_<level>.bin`, a line's name is its English text. `tools/voices.py` (`--check` after changing any line or its Polish;
  `--cast`: who has which voice, VOICES and WHO in it), `tools/voices_make.py` makes them (needs Chatterbox and Whisper, about 5 GB, outside the project). Cut-scenes and `level_story.gd` wait for the voice. Real people of today never speak (SILENT). `tests/voices.gd`.
- **Your hands at work** (asked: "no action and animation" while a task runs): `scripts/doing.gd`: HOW: the words on the screen -> movement, tool, sound, what flies off. The host says who's at work: `level.gd` `at_work()` -> view["work"]; others see folk.gd `working`; spotart.gd `progress()` (the fire sinks, the flag climbs).
  You press F once and stay close. **A new timed "F   ..." needs a line in HOW** (`python3 -I tests/spotlist.py`). `tests/working.gd`: a picture of every movement.
- **A clear sight picture** (asked): aiming, everything that's drawn fades from round the target (`level_hud.gd` `_clear_of()`, nametag.gd `unaimed()`), the name moves up.
- **Throwing and changing weapons** (asked): hold G: arc and ring (`level.gd` `_throw_to()`, `throw_arc()`: what's shown is what flies), up to 30 m; a grenade that lands by a machine goes off at once. Number keys work while a weapon loads, and it goes on loading while it's away (arms.gd `_loaded`). `tests/throws.gd`.
- **What you're told to do is there to see** (asked: "put out the fire", and there was no fire): `scripts/spotart.gd`: every view["spots"] gets its thing (WHAT: the words on the screen -> make_x before, done_x after, both_x always), and `stand()` puts one anywhere else (ambulance, truck, stove).
  **A new "F   ..." spot needs a line in WHAT.** `tests/spots.gd --after` photographs every spot of a stage before and after, `tests/look_at.gd --pts=` any place from three sides.
- **Green signs over the sellers** (asked: you had to know who they were): `scripts/shopsign.gd`: `sells()`, `picture()`, also used by minimap.gd. Colours: gold is where to go, red enemies, blue your side, violet what was dropped, green shops. `tests/signs.gd`.
- **What they leave behind** (asked): `level.gd` `_drops()`: about half of them leave their own weapon (`finds.gd` CARRIED), good ammunition ("ammo": kit["good"], the next 20 hits go through armour), something to throw, or food; in view["found"] as "arm:wz29", "ammo", "trap:grenade".
  Not weapons where LOYAL is false or the enemy is SOFT. `tests/loot.gd`. Pierogi: `tests/pierogi.gd` takes their picture.
- **The armoury and the inn, places to search, patrols** (asked): `scripts/lodges.gd` (`town.lodges`): houses of their own that stand where a stage begins, places in `scripts/data/lodges.gd` (found by
  `tests/lodges.sh`, 2 minutes: **again after changing a map or where a stage begins**, then `tests/snags.sh --more`); level.gd `_open_shops()`, RACKS (what hangs on the wall; the first is who sells it), PRICE. `scripts/caches.gd` + level.gd `_hide_things()` / `_turn_up()`: view["search"].
  `_prowlers()`: patrols on the way, not where `_prowl_here()` says no, nor in 1943, 1981, 1983 and with the monsters. The inn: `_read_board()` (a line out of that level's "what's true", and `_told_where`: the caches come on the map), `_rest_a_while()` once a stage.
  The pub and the restaurant are in rooms.gd SHOPS ("deep", `_tavern()`, `comfort()`), made up, with nobody's real name. folk.gd `sit_at()`: somebody on a chair. How many come: GD.DIFFICULTY "many", and `_ease()` for fewer where there's somebody to protect, one place to hold, or a boss ("ease" in a stage of level_story.gd); never two armoured cars where there was one. Tests: `tests/lodgecheck.sh` (all houses: in, buy, rest, read, out), `tests/caches.gd`.
- **What you keep, side jobs, the hidden things, your house** (asked): `scripts/extras.gd` (/root/Town/Level/Extras, on every computer). Profile: "kept" {level: {id, up}}, "with" (the level whose weapon you've chosen), "relics" {level: true}.
  The weapon: at the feast whatever you had in your hand last is kept (1 to 9: another one); `bring()` picks the chosen one, or the last won, if its year fits (`fits()`: no rifle in 1241; nothing in 1981, 1983 and team fights). kit["kept"] = 1, so that stages that wait for you to buy something don't
  count it. Tests with `--stage` bring nothing unless `--bring`. Side jobs: view["job"], one in a stage, from the notice board (`JOBS`: letter, goat, flour), marked blue (BLUE). The hidden thing: a "relic" casket among view["search"], found once for everybody.
  `scripts/data/relics.gd`: what they are and what's true about them, **only what sources agree on**; `scripts/relics.gd` builds them. The house: rooms.gd SHOPS "home", `_my_house()`: fifteen places, more furniture and company the more ages you've won. In the menus: "What you've found" (pages.gd `finds()`).
  Tests: `tests/home.sh` (`--pictures`), `--test=errands --level=X --stage=N --profile=t_home --bring`, `tests/wifierrand.sh` (35 s), `tests/findspage.gd`.
- **How you went down** (asked): `scripts/replay.gd` (/root/Town/Level/Replay, every computer for itself): remembers the last 6 s round you (15 times a second, shots, blows), `struck()` from hurt_me says who, `show_it()` plays the last 3.2 s with puppets and its own camera: behind whoever did it, then along with the bullet.
  Alone, everything waits meanwhile (`_fallen`); with friends the fight goes on, and `get_up` ends it. The words (`tell()`) stay on the screen while you're down. Profile "replay" (Settings). Off in tests unless `--replay`. `--test=replay --replay --level=X --stage=N` (a window: pictures).
- **What's coming** (asked: recon before a fight, which vehicles come and what stops them): `scripts/data/recon.gd`: the scouts' report, 22 s as a stage begins (`level_hud.gd` `_draw_scouts()`, where the keys are) and on the mission page. Read out of PLAY, or BY_HAND for the
  levels that aren't told that way (**change it there when their waves change**); STOPS: what stops whom. A weapon that bounces off a machine says so, and what gets through (`level.gd` `strike()`). `tests/recon.gd` prints them all.
- **The rocket launcher** (asked: only shooting on and on stopped a car in 2027 and 2032): "komar" in arms.gd ("blast"), `level.gd` `rocket()` / `_c_rocket`, `shot.gd` "rocket". Two for an armoured car. `tests/komar.gd` counts shots against every machine.
- **The very end** (asked): `scripts/ages.gd`, "level" `ages`, stage = chapter 1 to 8: every chapter loads the real town of that year behind a picture of the last one, which melts. After "pocket" (`next_level()`), and on the
  first screen. `--level=ages --stage=N`; `tests/ages.gd` (a picture), `tests/ages_all.gd --quick` (all of it).

- **The station since October 2024** (`scripts/station.gd`, /root/Town/Station, `town.new_rynek()` years): built from the railway's photographs in its own directions (s southwards along the front, d in from the
  street). `old_one()` leaves the 1979 building out of the map's walls and roofs, `level_ground()` flattens the ground under it (before the ground is built), `opens()` is the car park for the paths.
  The hall is open from the street, the terrace from the platform. 1981 and 1983 keep the ribbed one. Pictures: `st_south`, `st_front`, `st_mid`, `st_platform`, `st_terrace`, `st_hall`.
- `scripts/brickwork.gd` (extends landmarks.gd): slabs, bricks and windows along a front, shared by `station.gd` and `scripts/prison.gd` (/root/Town/Prison: ul. Eichendorffa's gatehouse and wall, from Commons photographs; `walls()`: 1945 and 1983 keep
  the whole ring). From 1920 to 1945 landmarks.gd builds gas lamps and high-backed benches. A constant in era_1648.gd is a constant in every era that extends it: RING there broke Volhynia once, so load all levels after touching it.
- **Nobody gets stuck** (asked: the worst kind of bug): `tests/snags.sh` (30 s) slides a player-sized body along every path of all 41 stages. `data/snags.bin` lists the squares with something solid in them; paths.gd
  shuts them (`_shut_snags`, again in `join()`). **After changing houses, walls, heights or things you can bump into: `tests/snags.sh --bake`** (90 s), which writes the list and looks again. A bridge's sides are shut too
  (`_bridge_sides`), and `floor_at` ends where the bridge does. `tests/steps.gd` (`--test=steps --box=x0,z0,x1,z1`) draws a place's heights and what's open.
  Two causes to remember: the player used to stop at anything over 11 cm (now `walker.gd _step_up`, 0.42 m: kerbs, stairs; `tests/kerbs.gd`), and bridges began with a kerb (now a ramp at each end: `RAMP` in town.gd,
  in the mesh and in `floor_at`).
- **A newcomer** (asked: play it yourself): `tests/newcomer.sh [levels]` (about 6 minutes for all): starts at the first screen, presses the real keys and knows only what the screen shows (`targets()`, F). It isn't passed or
  failed: it lists where it was LOST, STUCK or SLOW. It found goals without a mark (a level's `_marks()` gives several at once), banks you couldn't climb (`floor_max_angle` is 66 degrees now) and stages too hard to win
  (`_beaten` in level.gd: each time a stage is lost, blows hurt less and fewer come; not on hard). `tests/ramps.gd`: up and down the castle's platforms.
- The year is always on the screen (`level_hud.gd` `_where()`): a player in 2027 thought it was 1241, because the first weapon in your hands was labelled "Knight's sword, 1241". Never put a weapon's year on the screen in a level.
- **Never shut in a building** (asked): `walker.gd` `_keep_out()` puts you back if your middle has gone through a wall, `step_down()` gets you off a horse or out of a car where there's room, `shut_in()` / `get_out()`: F (or the menu's button) brings you
  out to the nearest place people walk. `level.gd` `_beside()`: where somebody gets up again (it used to be 1.5 m to any side, inside the house next door 19 times in 50 at the allotment). `tests/trapped.sh` (2 minutes): all of it, every stage.
- **Looking down the sights** (asked): `arms.gd` SIGHTS (height, zoom, how wide from the hip) and IRON (post and notch); the right button or Z; with swords the right button still keeps them off. `sights.gd` draws the telescope (the wheel: 4 to 10 times) and
  the red dot. A test's own player shoots straight unless `--loose`. `tests/game.pl 60 --headless --path . -- --test=aim` measures it; in a window it takes a picture of each gun.
- **Who's who** (asked: the enemies have to be easy to tell apart, EU, German or Russian armbands): `scripts/marks.gd`: every army's colours (bands on both arms, flags on chest and back, round the helmet), uniforms of their own, and the name the
  screen gives when you point at somebody (`level_hud.gd` `_point_at()`, `level.who_is()`). Everybody on your side wears white and red. Soldiers of 2027 and 2032 are Russian, German or EU: a level's ARMIES by stage, `level.army(id)`.
  The walking robots have the EU's stars on a big chest plate (asked). In 1943 the enemy stays a band and not a nation (plain black); no Nazi signs anywhere. Alpha 0.75 in a person's colours shines a little (folk.gdshader).
  Look: `--test=parade --who=now|war|old|machines` (a window: near, back, far, night) and `--test=faceoff --hud --level=X --foes=... --ours=...` (in a level, at 9, 22 and 45 m).
- **The leaders of 2032** (asked: names over their heads, show them, the Polish leader punching robots and people): `scripts/nametag.gd` (TAGS by kind, with a painted flag; seen through walls), kinds hero (Karol Nawrocki), leader (the US President),
  pmuk (Dominik Tarczyński), pmjp: `folk.gd` SUITS. They stand in a row as stage 3 begins, and each has a close look in the cut-scene (a shot with "who": cutscene.gd). His fists: `scripts/punch.gd`, `level.gd` `_pow()`, `fighter.gd` fall() with a
  direction longer than 1 (sent flying). `--test=fists --hud --level=pocket --stage=3`.
- **Red arrows** (asked: it was hard to tell enemies from townspeople): `level_hud.gd` `_draw_arrows()`: over every enemy you can see within 130 m; hollow while he hasn't noticed you; Settings has a switch (Profile "arrows"). Hitting one of yours says so.
- **The people of each story** (asked: longer cut-scenes with names and people): `scripts/data/cast.gd` (level -> stage or "end" -> who, what, kind, flag, what's said). `level.gd` `_bring_cast()` stands them near where you begin (`_cast_at()`), and the
  cut-scene goes round them (`_with_cast()`). Space is the next picture, Esc skips them all. `tests/cast.sh` (40 s): everybody has a place and the camera sees them. Kind "king" is Sobieski.
- **The big scenes** (asked: crazy, longer, the key people with their names; the leaders fight, John Paul II leads and never lifts a hand): `scripts/show.gd`: actors only for the cut-scene, on every computer for itself. `finale()` ends 2032 (about three
  minutes: HEROES, `_pope()`, the leaders, everybody, the victory), `ending()` ends every other level (a last charge, not in QUIET_ENDS, and everybody from cast.gd by name). A shot can have "begin", "cam", "exact", "then" (cutscene.gd).
  `tests/endings.sh` (40 s); pictures: `--test=ending --cuts --level=pocket --stage=3 --skip=15`, in a window with `--fixed-fps 20`.
- **Tactics** (asked): `fighter.gd` `_clever()`: two in five go round your side, those who shoot get behind a corner (`_corner()`) after a few shots or when hit. `level.gd` `_wave()`: 1.3 times as many, a third from another side (`_other_side()`, never over
  the river; ONE_SIDE: stages without it), and only `_at_once()` at a time: the rest wait in `_reserve` and come as others fall (`_foes()` counts them). Make a stage longer that way, not with more at once.
- **Positions** (asked): step "points" in level_story.gd (or `_posts_begin()` / `_posts_done()` anywhere): drive them off, stand there 9 s, the flag goes up; "counter" and "stand": they want it back. view["posts"]; `pole()`. `--test=posts` takes pictures.
  In level_story.gd "fight" steps with a "wave" get a second one, and "hold" steps last 1.3 times as long as written.
- **The map you click on** (asked, for the free walks): `scripts/atlas.gd` (`town.atlas`, M or Tab, open when a walk begins): 25 SPOTS on both map files; its pictures come from `--test=atlas_pictures` (again after a map file changes, then --import);
  `--test=atlas` (and `--map=east`) clicks every place and checks that you can stand there. On a walk your hands are empty until the wheel.
- **Park Roth's concert shell** (2010, from the town's own news and plan): on the edge of the round square with the twin towns' coats of arms, `landmarks.gd` `_concert_shell()`, placed by `town.gd` `_shell_place()` (the map file still has the old wrong guess).
  Guesses: its colours, the seats, which way round the square, which coat of arms lies where. The disused amphitheatre by the Oder is from the government's map; its look is a guess.
- **Easy, normal, hard** (asked: on easy nobody has to eat): `GD.DIFFICULTY` (hurt, many, hunger, heal, pay) and DIFFICULTY_SAYS (what the menu and the settings say). Alone you can change it in the middle of a game.
- **What a weapon can do** (asked): `Arms.meters()` (damage, range, speed), drawn by `level_hud.gd` `_meter()` in the shop and by weapon_bar.gd over your weapons. U in a shop makes the one in your hand better, three times: `level.gd` BETTER, `tuned(arm, kit)`:
  use that and never Arms.LIST for what a weapon does in a level. kit["up"] says how often.
- **Armour, gold, loyalty, food to find** (asked): `level.gd` ARMOUR (kit["hat"], kit["mail"]: 0, 1, or 2 for the stronger one), `ware()` one line of a shop, PAY (what an invader's worth, 2.5 times fighter.gd's), `_loyal()` with `data/ranks.gd` (each rank
  10 more health, kept in the profile; `full` is your health when whole: never write 100 for it), `view["found"]` with `_scatter()`, `_leave_food()`, `finds.gd`. In Volhynia nobody gets loyalty for killing (LOYAL = false). `tests/finds.sh`; `tests/look2.gd` (`--hud`) six pictures.
  A new function or variable in level.gd must not have a name that a level already uses: load them all (`--test=words` does).
- **Escorts** (level_story.gd `_escort`): people follow within 26 m of a player, or 90 m once somebody's being led; those left further behind wait, are counted on the screen, and the marker goes to the nearest of them.

- **The picture: sharp first, fancy light second** (asked, 23 December 2026: it looked soft beside Goat War Front, and ran at 31 to 36 on an M3 in full screen): `autoload/settings.gd` PICTURES (low, high, ultra; Profile "picture", "high" unless chosen),
  `draw_size()` whenever the window changes, `_process()` steps the sharpness down when the graphics card can't keep up and back again (not in tests, unless `--auto`), `window()` (full screen, or most of the screen).
  High has no MSAA (5 ms) but SMAA, and draws 1200 lines: 51 to 76 in full screen on the M3, 58 to 60 with the step down. FSR 1, not 2: the second smears leaves in the wind.
  Trees and grass have simpler versions for further off inside the mesh (`props_trees.gd` `_bark_lods`, `_leaf_lods`, LOD_M; `mesh_lod_threshold` keeps the distances the same on every screen), in squares of TREE_TILE: a square gets simpler all at once.
  Measure with nothing else running: `tests/fps.gd` (`--old`: as it was up to 0.9.6), `tests/cost.gd` (what each effect costs; `--parts` each part of the town; `--add` one after another), both with `--disable-vsync` before the `--`. `tests/picture.gd`: choosing another one in a game.

- **Close up** (asked, 23 December 2026: walls, cobbles, faces and clothes that look right from a metre away): the shaders add relief and grain only near you (`near`, 6 to 20 m) by turning the light, so it costs next to nothing (51 against 52 at full screen):
  walls (plaster, hair cracks, bricks where it came off: `worn` by year in town.gd, stone foot, frames that stand out), ground (each cobble has its own round top; moss, gravel, asphalt), roofs, `built.gdshader` (what landmarks.gd and the eras build by hand).
  People: `scripts/face.gd` (a head with a brow, sockets, nose, lips, eyes with lids; a hand with fingers, left and right), `folk.gd` `_smooth()`, `_feather()`; what something's made of is in the colour's alpha (A_SKIN, A_HAIR, A_HIDE; list at the top of folk.gdshader).
  A person takes about 20 ms to make the first time, so `folk.gd` `ahead()` makes a level's people while the town loads (on the main thread: on several at once it crashed, once in fifty games): who they are is in `scripts/data/kinds.gd`, written by `tools/kinds.py` (**run it after giving a level somebody new**; `--check`).
  Godot flips NORMAL by itself on the back of a face (cull_disabled): don't do it again in a new shader, or it goes black.
  `tests/closeup.gd` (`--out=name --only=walls,ground,faces`, a window) photographs it all; `tests/build.gd` times the people.

- **The beasts and the brewery** (asked: `LEVEL-BEASTS.md`, `LEVEL-BREWERY.md`): `level_beasts.gd` (2026, eastern map) and `level_brewery.gd` (2026, the castle), both told with level_story.gd; era `era_wilds.gd` (/root/Town/Wilds); bodies in `creature.gd`;
  the brewhouse and its bar in `rooms.gd` (`BREWERY`: beer in every level near the castle, `town.floor_at` knows its floor). `level.drop(id)`: somebody leaves the story without falling. Tests: `tests/story.sh beasts brewery`, `tests/hunted.gd` (pictures), `tests/lookwalls.gd --box=` (where the map's walls are), `tests/hall.gd` (the brewhouse's squares).
  Its stages have "cell": 1.0: with squares of 2 m the columns shut half the hall. Do the same for any level that fights indoors.
- **The dragon** (`LEVEL-DRAGON.md`): `level_dragon.gd` (2026, eastern map): the leszy, the bies, the Wawel dragon and three sheep full of sulphur. `tests/story.sh dragon`.
- **High ground** (asked: "the high ground for overwatch and sniping would have mainly been from buildings or towers"): `scripts/highground.gd` (/root/Town/High, `town.high`, the town's own map, today and from 1920 on where people shoot): LOOKOUTS you climb with F (a gallery under the belfry
  of the Assumption, 31 m up; a timber lookout in the castle's yard), every computer for itself. The netting that keeps you from falling is on layer 16: only walkers feel it. In a "hold" step you hold what you can see from up there (`_reach_from`).
  Marksmen: level.gd `_perch(kind, near, n)` finds roofs from which most of `near` is in the open (`_roof_by`), fighter.gd `_perched()` aims 2.5 s (`_glint()`: you see the sun on his glass) and `snipe()`s; running, he mostly misses. "roofs" in a stage of level_story.gd; "clear" with the tag
  "roofs" shows where they lie. Whoever isn't cleared slips away with the step. They're never knocked off their feet (`stagger` returns: one fell through the roof into the house). When you're up, those with guns look for a place that sees the railing (`vantage()`), blades keep out of sight.
  Tests: `tests/high.gd` (climb, can't fall off, roofs; pictures), `tests/snipertest.gd` (can every one be hit?), `tests/fromtower.gd` (do they fight you up there?), `tests/inwalls.gd` (who gets into a wall, and when).
- **The oath** (asked: cut-scenes like the really hardcore Warhammer 40,000 videos: slow pans over the warriors, their weapons and faces, why they'd die for Poland): `scripts/oath.gd` (extends show.gd) with the words in `scripts/data/oaths.gd`: before a level's first stage and,
  shorter, before its last. A row of its own people in drained colours, one fire, smoke and sparks; one line to a picture, in capitals ("vow" in cutscene.gd), a drum on every cut. "quiet" where nobody should shout (1943, 1981, 1983). `tests/oaths.sh` (all of them); `tests/oath.gd` in a window takes the pictures.
  Never copy Warhammer's own words, names or signs: only the way it's filmed.

## Playing together
- `autoload/net.gd` comes from Fog Apocalypse (hosting, finding, joining, codes, rejoining; read that project's CLAUDE.md for what was learnt). There's no lobby: the host goes
  straight in and friends drop in. `scripts/together.gd` (/root/Town/Together) is what happens in the town: friends send `_c_*`, the host decides and answers `_s_*`.
- Change `NET_VERSION` in `scripts/data/game_data.gd` when messages change. Check everything a friend sends. Ports 24790-24792.
- **A friend asks until the host answers** (found 23 December 2026, one time in five on a bad Wi-Fi): in the next level a friend stopped asking to come in as soon as the stage was known, and the stage is told to everybody, so whoever heard it first never got their
  weapons and armour. Now `_let_in` in level.gd is only true once the host has sent the friend's things. The Wi-Fi tests each have their own ports and log files: keep it so, or they spoil each other side by side.
- `tests/wifi.sh` (15 s): joining from the list, leaving, coming back with your gold, four at once, a wrong code. Must say ALL GOOD. One Mac can't show Local Network
  trouble between two real computers.
- **`tests/badwifi.sh` (80 s): everything that goes wrong on home Wi-Fi**: 6% lost and 90 ms late (`tests/badwifi.py` sits in between), 7 s of nothing, the host leaving, a friend's computer dying and *Join again*,
  a late host, a game heard but not reached, the menu's own buttons, the ending together. Add a case for every new Wi-Fi bug.
- **The first start on a computer** (found from the owner's own connection.log, on two real Macs): the graphics card's compiler builds every kind of material the first time, about 2 s each. The first town stood still for 38 to 100 s, and the
  Wi-Fi with it, so the host couldn't be joined. Now `scripts/getting_ready.gd` draws each kind once on the first screen, with a bar (56 s here, once per computer and version: Profile.data["ready"]; `--warm` does it again).
  A new shader or a new kind of StandardMaterial goes in its lists (`--test=kinds` prints what a level needs; shaders written in code live in `scripts/data/made.gd`). To measure it you need an app this Mac has never run: a copy of a build with another
  CFBundleIdentifier and its own HOME. Don't copy Godot itself for that: macOS asks the owner about it. Godot's shader baker makes files it can't read back (4.8).
  In net.gd: `loading` (told to everybody as "busy"), 100 s of patience while either side loads and the usual 20 s after (`settled()`), joining tries for 75 s, and a broken connection goes back in once by itself (`_back_t`). `--freeze=40` in badwifi.sh.
- **Safety on the Wi-Fi** (reviewed 22 December 2026): the last four cases of badwifi.sh are somebody trying to spoil it (`tests/badwifi.sh rude`, 22 s; `tests/liar.py`). Rules for new messages: the host checks who, where they stand, that numbers
  are finite, and how often (`together.often()`); a player's own number (`pid`) never goes to other friends; text from others goes through `Net._plain()`; nothing from a message or the save folder is ever opened with `load()`.
- Learnt here: a friend asks to come into the level again when the answer's slow, so the host must only put them at the start once (`_met`), or they're snatched back. At most 40 fighters in one message (`_send_fighters`).
  Every `@rpc` starts with `if not is_inside_tree(): return`. The built Mac app needs its own program ID (`tools/own_uuid.py`, done by build_apps.sh) or macOS keeps it off the Wi-Fi without asking; `tools/check_lan.sh` looks.

## Checking
- `tests/level.sh` (about 60 s, needs the computer to itself): a computer player plays the four stages of 1241 at once, faster than real time; each must say ALL GOOD.
  `tests/fall.sh` (about 100 s, alone too): the same for the Fall (`play2027.gd`). `tests/wififall.sh` (40 s): a friend in the Fall loads the handcart, shoots,
  gets angry, carries a wounded man, goes down and gets up. `tests/probe.gd` is a scratch test for looking into one thing.
- **Team fights** (asked): `scripts/level_teams.gd` ("teams"): team by the order people came (host White); `target_body.gd` gives each player of the other
  team a body to hit; `pvp()` -> host `_pvp()`; down 5 s, up at your base; first to 15 or ten minutes. `tests/wifiteams.sh` (40 s).
- **The monster hunt** (`LEVEL-HUNT.md`): `scripts/level_hunt.gd` ("hunt", 2027); fighters strzyga and poludnica; a level's `_number(n)` takes 1-3 outside shops.
  `tests/hunt.sh` (about 60 s, alone).
  `tests/pocket.sh` (about 60 s, alone): the computer player plays 2032 (`play_pocket.gd`).
  `tests/allot.sh` (about 60 s, alone): the computer player plays Uncle's allotment (`play_allot.gd`). `tests/where.gd --pts="x,z;x,z" --ref="x,z"`
  says whether places are open and joined on the paths, and what walls are near (for a stuck computer player).
  `tests/game.pl 60 --path . --resolution 1280x720 --position 3200,2200 -- --test=cuts --cuts --year=2027 --stage=N` films a stage's cut-scene into shots/.
- Seasons (asked): `town.set_season("summer"|"bare"|"winter"|"autumn")` swaps the trees (bare oaks and birches: `props_trees.gd` "bare"), snow on the ground, walls and
  roofs, dry grass, and hides the grass near you in winter. A level's SEASONS gives each stage's; `--season=winter` for pictures. Today's town only.
- Cut-scenes: `scripts/cutscene.gd`, shots in each level's CUTS (stage or "end"). They don't play in tests or pictures unless `--cuts`.
  `tests/wifi1241.sh` (40 s): a friend joins 1241, buys, fights, goes down and gets up. `tests/film.sh 2 4` films the computer player (pictures every 7 s into shots/).
  `tests/kit.sh` (25 s): every weapon, armour, food, trap, the horse and the wagon in 1241, and that the shops only sell what belongs to 1241.
  `tests/loads.sh [--year=1241]` (5 s): does it load. Add `--clock` to see how long the parts take.
- `tests/check.sh` (20 s, no window) must say ALL GOOD. `tests/shots.sh [names]` takes pictures into `shots/`, in a window off the screen.
- `tests/shots.sh "" --audit=24 --seed=3` photographs 24 random street corners: the best way to find ugly places. The same seed gives the same corners, to compare before and after.
  `tests/game.pl` runs the game for the tests and stops at once if a script doesn't load. Independent checks can run side by side; measure frames per second with nothing else running (45-60 on this Mac).
- Godot keeps its own converted copy of every picture in .godot/imported: after changing one, run `godot --headless --path . --import`
  (Play Racibórz.command does it when something in art/ or data/ is newer). previews/ and shots/ have a .gdignore so Godot leaves them alone.
- Never add collision shapes one at a time to a body that's already in the world: fill it first (4,500 car shapes took 18 s the other way).
- Colours in the map file are ordinary sRGB: the shaders turn them linear with pow 2.2. Colours written in a shader are already linear.
- The height map's collision shape must be scaled evenly (Jolt), so heights are divided by the cell size.

- **Apps without Godot:** `tools/build_apps.sh` (macOS, Windows, Linux into builds/, not committed; `export_presets.cfg`: `data/*.bin` has to be in include_filter, tests/ is left out so `--test=` doesn't work in them, `--shots=` does).
- Pictures' angles (`_shots` in town.gd, [name, x, z, height, turn, tilt]): 0 looks north. Look at a new thing from two sides before deciding it isn't there.

## Known gaps
- Buildings were measured in 2017. Done by hand from photos: the Rynek, ul. Długa's colours, the castle, the prison tower and town wall, the Holy Spirit church, the station square, the Strzecha,
  the old hospital, the court, the post office, the prison, the water tower on ul. 1 Maja. The station's sizes are read off photographs. Guesses: which colour belongs to which house in ul. Długa beyond the Rynek end,
  where Halinka stands, Park Roth's islet. The line of the prison's wall, the parked cars and the trees on the lawns are made up. The prison's gatehouse is from photographs; behind it is guessed. The town looks modern in every era so far.
- Check positions against the map files before building something by hand (`OIOR_L` has the historic walls; Commons photos have coordinates): the prison tower was first put 450 m away from where it stands.
- Credit when released: GUGiK (Polish national mapping agency) data, and OpenStreetMap if any of it is used.

## The repo is public (MIT)
No private details: no addresses, exact places that belong to somebody, emails, network names or saves. The President on the radio in 2027 (phase 0) is never named; the one in 2032 is, with the owner's OK. Commits use the GitHub noreply address.
