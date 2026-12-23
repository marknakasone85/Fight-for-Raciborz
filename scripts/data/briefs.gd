extends RefCounted
## What each mission is about, in a few words, for the first screen and the mission page (Tab): [title, year and place, the story, what you do]

const OF := {
	"fall": ["The Fall", "Racibórz, 2027", "Soldiers are coming from the east and the last train has gone. The town falls in one night; only the castle holds out.",
		"Load the handcart, bring people over the river, hold the bridge, and get everybody into the castle before the gate shuts."],
	"allotment": ["Uncle's allotment", "Racibórz, Holy Thursday 2027", "The castle has four hundred people in it and nothing to eat. Your uncle had an allotment on the other side of town.",
		"Cross the town with the handcart without being seen, take the gardens back, dig the first bed and cook the first meal."],
	"1241": ["The Mongols at the gate", "Racibórz, January 1241", "A Mongol army is riding towards a town built of wood. The Duke's castle on the island is the only safe place.",
		"Buy a weapon on the market, lead people to the castle, hold the bridge and the gate, and find the one arrow the legend tells of."],
	"1648": ["The Wild Fields", "East of Racibórz, June 1648", "The Cossacks have risen, and riders are crossing the open country. The villages have only a few soldiers and their own wagons.",
		"Bring the carters home over the bridge, walk with the Corpus Christi procession, then hold a fort made of wagons until dusk."],
	"maze": ["The hedge maze in the wood", "The Obora forest, July 1648", "The stragglers of the war are hiding in the wood, and somebody has stopped the springs the town drinks from.",
		"Find your way through the wood and the maze, clear the pond, and open the springs with the help of the Bee Man."],
	"1683": ["Sobieski rides for Vienna", "Racibórz, August 1683", "King Jan Sobieski is on his way to save Vienna, and tonight he sleeps in Racibórz with his army.",
		"Stop the night riders, keep the King safe at supper, and ride with the winged hussars."],
	"1794": ["The scythes", "Racibórz, September 1794", "Poland is being divided up, and Kościuszko has called on the farmers. In the forge on ul. Długa scythes are being beaten straight.",
		"Get past the patrols, bring the iron to the forge, and take the guns on the Rynek with scythes in your hands."],
	"haiti": ["The Poles of Haiti", "Saint-Domingue, 1802 to 1803", "Wojtek joined Napoleon's army to win Poland back, and was sent across the ocean to put down people fighting to stop being slaves.",
		"Look round, listen, and choose the right side. You never fight the Haitians: they win their own freedom, and you help."],
	"1920": ["The Miracle", "Poland, August 1920", "The Red Army is marching on Warsaw. In a back room Lieutenant Kowalewski has broken its code.",
		"Put up the aerial, cut and tap the enemy's wires, and break through the gap while they can't hear each other."],
	"1921": ["The Uprising", "Racibórz and the Oder, May 1921", "Upper Silesia has voted, and now it's fighting over which country it belongs to. Miners and railwaymen have taken up arms.",
		"Take the railway points, deal with Bruno's armoured train, and get over the water."],
	"1943": ["Volhynia: bring them home", "Volhynia, July 1943", "Bands are burning the Polish villages. Some neighbours join them, and others risk their lives to warn people.",
		"You win by saving people, not by killing. Warn the farms, get the people out, and bring them over the river Bug."],
	"1945": ["Fire from both sides", "Racibórz, winter 1945", "One army is leaving and another is coming, and the town is burning between them. People are sitting in the cellars.",
		"Lead people from cellar to cellar, get the prisoners out of the prison, and live to see the end of the war."],
	"1981": ["Solidarity", "Racibórz, December 1981", "Martial law. There are tanks in the snow, and it's forbidden even to meet. Nobody gets killed in this mission: people fall and get up again.",
		"Print the leaflets and spread them, bring food to the strikers, and stand up to the riot police's shields."],
	"1983": ["Be not afraid", "Racibórz, June 1983", "The Pope is coming home to Poland. A bus wants to go and see him, and somebody doesn't want it to arrive.",
		"Get the bus on the road, stand together at the prison gate, and wait for a helicopter that isn't in the programme."],
	"pocket": ["The last Polish pocket", "Racibórz, 2032", "Five years after the Fall, Racibórz is the last free place in Poland. But help is on its way from America, Britain and Japan.",
		"Free the people in the camp, stop the machines, and take your country back."],
	"ages": ["From 1241 to today", "One square, eight hundred years", "The same place, through every age you've fought in. There's nothing to do but look.", "Watch. Space goes on to the next one."],
	"hunt": ["Monster hunt", "Racibórz, by night", "Old Silesian stories say what lives in the river, in the attic and in the corn at noon. They were right.",
		"Hunt the drowned, the strzyga and the noon lady. Bullets hardly slow them down: use iron, and answer her riddles."],
	"beasts": ["The beasts", "Round Racibórz, October 2026", "Something with red eyes is flying over the canal bridge. Something with very big feet lives in the Obora forest. And on the bald hill there's a fire at midnight.",
		"Light the lamps for the moth man, follow the footprints into the forest, and tip over the witches' pots. Not everything you hunt has to die."],
	"dragon": ["The dragon", "Round Racibórz, October 2026", "Three people have been walking in circles in the Obora forest since noon. Somebody is hoarding sulphur at a crossroads. And something at the gravel pits is eating sheep, whole.",
		"Give the lord of the forest his oaks back, take the devil's sulphur, and beat the Wawel dragon the way the shoemaker's boy did: with a sheep, a great thirst and a lake."],
	"brewery": ["The castle brewery", "Racibórz castle, October 2026", "The old brewmaster took his recipe to the grave. His notebook says it's in the deepest cellar. So is something else.",
		"Brew the first barrel, keep the cellar goblins off it, and face the basilisk. Its look kills: hold up the copper tray, or turn away."],
	"teams": ["Team fight", "The castle against the Rynek", "Two teams, one town. For playing with friends on the same Wi-Fi.", "The first team to fifteen wins, or whoever's ahead after ten minutes."],
}


static func of(id: String) -> Array:
	return OF.get(id, [])
