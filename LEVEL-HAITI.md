# Side quest: the Poles of Haiti, 1802 to 1804 (asked)

`--level=haiti --stage=N`, year 1803. It stands after phase 4 (1794) in the menu, because that's where Poland disappears from the map. The story goes there from 1794 and on to 1920.
Wojtek is made up. It's the Haitians' revolution: **they lead it and they win it, and you never fight them, in any stage.**

| Stage | When | What happens |
|---|---|---|
| **1. The landing** | September 1802, day into dusk | Off the ship with the Polish Legions. Water for the men with fever. The march to the burned plantation. The mill with chains on its beam, the huts, the account book with people in it. Nobody to shoot at. |
| **2. The order** | a month later, night | Eight people are to be shot at sunrise, by the Poles. Cut them loose without the sentries seeing (or with). The French come. Take the eight up the path; Cécile's people are in the trees. She gives you a machete. |
| **3. Vertières** | 18 November 1803, dawn | Beside General Capois: the barricade, the ridge under cannon fire, the guns turned round, the fort held, Captain Morel. |
| **The feast** | 1 January 1804 | Soup joumou. Wojtek explains pierogi. |

- **Map:** `tools/haiti.py` makes `data/haiti.bin` (3 s): a made-up piece of coast, 1.2 km across, nothing measured. `scripts/era_haiti.gd` (/root/Town/EraHaiti) builds the ship,
  the houses, the burned great house, the boiling house, the cane mill, the huts, the camp, the fort and the cane. `town.map` is "haiti" and so is `old_book`.
- **People** (folk.gd `UNI`): french, francais (the same men while they're still on your side), frofficer, polonais, indigene, maroon, capois, hman, hwoman. `--lineup=haiti`.
- **Weapons:** Charleville musket with its bayonet, machete; a lancer's szabla and a flintlock pistol to buy.
- **What's true** is on the last screen: the Legions, the ones who refused or changed sides, Capois at Vertières, the citizenship of 1805, Cazale.
- In 2032 a letter comes from Cazale, in with the American flour.
- The Polish lancer's lance is in the camp shop (stage 3; twice as strong from a horse), and on the supply lorry in 1920.
- **Not yet:** more than one ending to stage 2.
