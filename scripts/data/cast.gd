extends RefCounted
## The people of each story (asked: longer cut-scenes, with names and people). They stand near where the stage begins, their name over their head, and the cut-scene goes round them one by one:
## level -> stage (or "end") -> [[name, what they are, kind (folk.gd), flag or "", what's said about them]]. No line: they're there, but you've met them already.
const OF := {
	"fall": {
		1: [["Stationmaster Wilk", "who stayed", "today", "", "He has announced trains here for thirty-one years. Tonight he announced the last one, switched the board off, and took his cap home for his grandson."],
			["Basia", "from the second carriage", "today_w", "", "Two children, one bag, and a cat in the bag. She got off because the driver said there was no more line. She doesn't know anybody in Racibórz. She does now."]],
		2: [["Sergeant Kowalczyk", "of the rear guard", "trooper", "pl", "Four soldiers and a wall of sandbags under the railway. His orders were to hold until midnight. That was yesterday."]],
		3: [["Lieutenant Rak", "the engineer", "trooper", "pl", "He built bridges for the army for twelve years. Tonight he has four charges and an order to blow one up, and he's been reading the order over and over, as if it might change."]],
		4: [["Captain Sowa", "of the castle", "trooper", "pl", "He has lost six cities since the spring. He says so himself, before anybody asks. But none of them had walls."],
			["Doctor Lis", "in the chapel", "today_w", "", "The chapel of St Thomas is her hospital. There are forty beds and a hundred and ten people in them."]],
		"end": [["Captain Sowa", "of the castle", "trooper", "pl", "Six cities lost, one kept. He's asleep on his feet by the gate, and nobody's going to wake him."]]},
	"allotment": {
		1: [["Mr Zenek", "your neighbour", "today", "", "He came to borrow a drill in 2019 and never quite left. He'll push the handcart. He'd like it to be known that his knee hurts."]],
		2: [["Mrs Jadwiga", "hut number nine", "today_w", "", "She's been under her bed for two days with a jar of gherkins and a rolling pin. She's saved both for a special occasion."]],
		"end": [["Mr Zenek", "your neighbour", "today", "", "His knee's better. He says it's the air. He has already borrowed the spade."]]},
	"1241": {
		1: [["Bolko", "the smith", "smith", "", "Everything iron in this town came off his anvil: the hinges, the ploughs, the bell's tongue. Since Sunday he's made nothing but points."],
			["Father Mikołaj", "of St James's", "monk", "", "He says St Hyacinth fed half of Kraków on pierogi when the Mongols burned the fields. He has a big pot, and he's hoping."]],
		2: [["Jagna", "who won't leave her cow", "woman", "", "The children are over the bridge. The bedding's over the bridge. The cow doesn't like the bridge. So Jagna's still here."]],
		3: [["Lasota", "the hunter", "bowman", "", "He can hit a running hare in the mist. He has never in his life shot at a man, and he keeps saying so."]],
		4: [["Lasota", "the hunter", "bowman", "", "There's a story in his family about a crossbow at the bottom of the well. Nobody has ever been frightened enough to go and look."]],
		"end": [["Lasota", "the hunter", "bowman", "", "One arrow. He'll tell it for forty years, and every year the shot will be a little longer."]]},
	"1648": {
		1: [["Bartosz", "the hajduks' sergeant", "hajduk", "pl", "Blue coat, red cap, and a voice you can hear in Gliwice. He has nine men to guard twelve villages. He's counted twice."]],
		2: [["Father Melchior", "of Brzezie", "priest", "", "The procession has gone round these fields every June since his grandfather's grandfather. He isn't going to be the one who stops it."],
			["Old Kuba", "the headman", "man", "", "Sixty years old, and he has seen three armies. All three ate his hens."]],
		3: [["Old Kuba", "the headman", "man", "", "Wagons in a ring, chained wheel to wheel: he saw it done when he was a boy. He never thought he'd have to remember how."]],
		"end": [["Bartosz", "the hajduks' sergeant", "hajduk", "pl", "Nine men, twelve villages. He counts them again at dusk. Still nine. Still twelve."]]},
	"maze": {
		1: [["Walenty", "the forester", "man", "", "He planted some of these oaks. He talks to them, and he says they answer, only slowly."]],
		2: [["Kasia", "who picks berries", "woman", "", "She's the only one who has walked the hedge maze in the dark. She was nine, and she was running away from a goose."]],
		4: [["The Bee Man", "Obora's hermit", "monk", "", "Forty hives and no neighbours, and that's how he likes it. The bees decide who comes in."]]},
	"1683": {
		1: [["Captain Zbroja", "of the castle", "captain", "pl", "The King of Poland is a day's ride away with twenty-five thousand horsemen, and the captain has just been told they'll all want supper."]],
		2: [["Marysia", "the King's cook", "woman", "", "She has cooked for the King in a tent, in a marsh and once under fire. She has never yet burned the onions."]],
		3: [["Jan III Sobieski", "King of Poland", "king", "pl", "He's on his way to save Vienna. He slept in this town, heard mass, and wrote to his wife: he writes to her every night. Then somebody shouted that the Turks were at the gate."]],
		"end": [["Jan III Sobieski", "King of Poland", "king", "pl", "He finished his soup standing. Three weeks later the winged hussars came down the hill at Vienna, and the whole world heard about it."]]},
	"1794": {
		1: [["Teresa", "who prints things", "woman", "", "The press is under the hay. The ink is soot and linseed oil. If they find it, it's the fortress for life, so she'd be glad if you didn't dawdle."]],
		2: [["Bartek", "the reaper", "kosynier", "pl", "He cut this summer's barley, and somebody else locked it up. He isn't a soldier. He's a man who's very good with a scythe, and very cross."]],
		3: [["Bartek", "the reaper", "kosynier", "pl", "They say a man called Bartosz Głowacki put his cap over a cannon's fuse at Racławice. Bartek has a cap too. He's been looking at it since dawn."]],
		4: [["Teresa", "who prints things", "woman", "", "She has printed tomorrow's sheet already. It says the river is ours. She'd be glad if somebody made it true before the ink is dry."]],
		"end": [["Teresa", "who prints things", "woman", "", "For once she can print it in daylight. It has two spelling mistakes in it, and nobody has ever loved a page more."]]},
	"haiti": {
		1: [["Kuba", "from the next village", "polonais", "pl", "They were promised that if they fought for France, France would give them Poland back. They were given a ship, and nobody would say where it was going."]],
		2: [["Cécile", "who leads the camp", "hwoman", "ht", "She was born a slave and she's going to die free, and not for a good long while yet. She looks at your uniform for some time. Then she looks at your face."]],
		3: [["Kuba", "from the next village", "polonais", "pl", "He's turned his coat inside out, so that nobody makes a mistake. \"For our freedom and yours,\" he says. It wasn't a slogan yet. It was only what he meant."]],
		"end": [["Cécile", "who leads the camp", "hwoman", "ht", "The new country's law will say that the Poles may stay, as citizens. She says that's only right. She also says the soup's getting cold."]]},
	"1920": {
		1: [["Jan Kowalewski", "Lieutenant, codes", "legion", "pl", "A chemist by training and a listener by nature. He was only standing in for somebody that night. By the end of August he had read about four hundred of their messages."],
			["Hanka", "from the telephone exchange", "woman", "", "Six years of \"Connecting you now.\" She knows every wire in this town, where it goes and who's in love with whom at the other end."]],
		2: [["Sergeant Mazur", "of the infantry", "legion", "pl", "He's fought for three emperors, and he didn't like any of them. This is the first time he has had a country to do it for."]],
		3: [["Sergeant Mazur", "of the infantry", "legion", "pl", ""]],
		"end": [["Jan Kowalewski", "Lieutenant, codes", "legion", "pl", "They'll call it the Miracle. He thinks that's fair enough. But he'd like somebody to mention the arithmetic."]]},
	"1921": {
		1: [["Rozalia", "who knows the railway", "woman", "", "Her father was a signalman and so was his. She can tell you which train it is by the rails, before you can hear it."]],
		2: [["Wojciech", "a miner from Rybnik", "insurgent", "pl", "Fourteen years underground. He says the difference up here is that when something goes bang, you can see who did it."]],
		3: [["Wojciech", "a miner from Rybnik", "insurgent", "pl", ""]],
		"end": [["Rozalia", "who knows the railway", "woman", "", "She has put her father's cap on, and she's waving the first train through herself."]]},
	"1943": {
		1: [["Hanka", "the schoolteacher", "woman", "", "Eleven pupils on Friday. She has written all their names on a page and sewn it into her coat."],
			["Petro", "their Ukrainian neighbour", "man", "", "He came over the fields in the dark to warn them. If the band finds out, they'll burn his house too. He came anyway."]],
		2: [["Father Jan", "of Lipówka", "priest", "", "He could have gone to the town on Friday. He said that if everybody was coming to church on Sunday, somebody ought to be there."]],
		3: [["Franek", "an engine driver from Racibórz", "partisan", "pl", "He drove the last train that got through. He has a bridge, a wagon, and two hundred people to get over the river."]],
		"end": [["Hanka", "the schoolteacher", "woman", "", "She unpicks the lining and reads the names out loud. Eleven times, somebody answers."]]},
	"1945": {
		1: [["Zosia", "a messenger", "woman", "pl", "Sixteen. She knows the cellars better than the rats do, and she's better at whistling."]],
		2: [["Major \"Jodła\"", "of the underground", "partisan", "pl", "Nobody knows his real name. He says that when it's over he's going to put it on a brass plate, by the door."]],
		3: [["Father Ludwik", "of the Assumption", "priest", "", "There are bottles of petrol among the communion wine. He's labelled them, very clearly, twice."]],
		"end": [["Major \"Jodła\"", "of the underground", "partisan", "pl", "The brass plate says Stanisław. He polishes it with his sleeve every morning."]]},
	"1981": {
		1: [["Ala", "a printer", "today_w", "", "Shoe polish for ink, a mangle for a press, and a neighbour who coughs loudly when somebody's coming up the stairs."]],
		2: [["Grzegorz", "a welder", "striker", "pl", "He's never made a speech. Yesterday they put him on a barrel in front of two thousand people, and he said, \"Well. We're staying.\" It was enough."]],
		3: [["Father Stefan", "of the parish", "priest", "", "He's left the church door open and the lights on. It's cold, it's Christmas Eve, and there's always one more place at the table."]],
		"end": [["Ala", "a printer", "today_w", "", "Eight more years. But tonight the ink is dry, everybody's here, and the carols are very loud indeed."]]},
	"1983": {
		1: [["Grzegorz", "a welder", "striker", "pl", "The Pope's in Poland and the buses are \"being repaired\", all of them, on the same day. Grzegorz has brought his tools."]],
		2: [["Ala", "a printer", "today_w", "", "Her brother's behind that wall. She's brought four thousand people to sing to him."]],
		3: [["Father Stefan", "of the parish", "priest", "", "He was told to expect a helicopter. He told the bishop, the bishop laughed, and then they both heard it."]],
		"end": [["Ala", "a printer", "today_w", "", "\"Do not be afraid,\" he'd said. She looks round the square. Nobody is."]]},
	"grom": {
		1: [["Major \"Borsuk\"", "of GROM", "operator", "pl", "In 1981 he printed leaflets in a cellar in Racibórz. In 1990 somebody asked him whether he'd like to build an army unit out of nothing. He asked when he could start."],
			["Doctor Ania", "with the aid convoy", "today_w", "", "She was supposed to stay for three weeks. She has already told the ministry that she can't hear them, the line's so bad."]],
		2: [["The lady from The Hague", "who has the paper", "today_w", "", "She has spent two years talking to widows. She carries the paper herself. She wouldn't let anybody else."]],
		3: [["Mike", "of the US Navy SEALs", "seal", "us", "From Nebraska, a thousand miles from any sea. He has trained with the Poles on the Baltic in January. He says the Gulf is a bath."],
			["Corporal Owen", "of the Royal Marines", "marine", "gb", "He'll be here with the first boat in the morning. He's been promised breakfast, and he hasn't been told what it is."]],
		4: [["The old man", "who walked eleven hours", "man", "", "One of the nurses sat up four nights with his granddaughter. He doesn't call it being brave. He calls it paying a debt."]],
		"end": [["Major \"Borsuk\"", "of GROM", "operator", "pl", "Twenty out of twenty. He counted them twice on the way out and once more at the table. Then he sat down, and he slept with a fork in his hand."]]},
	"hunt": {
		1: [["Grandmother Ela", "who remembers", "woman", "", "Everybody stopped believing her stories about sixty years ago. Tonight there's a queue at her door."]]},
	"beasts": {
		1: [["Mirek", "who drives a lorry", "today", "", "Eleven years at the wheel and never a scratch. Tonight something flew beside his window at ninety and looked in."],
			["Grandmother Ela", "who remembers", "woman", "", "She knew about the drowned before anybody. She's brought a thermos, a folding chair and a sabre."]],
		2: [["Olek", "the forest ranger", "today", "", "He counts the deer every evening. Lately, he says, something has been counting him."]],
		3: [["Grandmother Ela", "who remembers", "woman", "", "She was invited up here once, when she was nineteen. She said she had to wash her hair."]],
		"end": [["Grandmother Ela", "who remembers", "woman", "", "She has taken the biggest pot home. It's a good pot, she says, once you've scrubbed it."]]},
	"dragon": {
		1: [["Olek", "the forest ranger", "today", "", "He has walked this forest for nineteen years and never been lost. Today he was lost for ten minutes, and he won't talk about it."]],
		2: [["Grandmother Ela", "who remembers", "woman", "", "She has a kilo of salt, a sabre and a flask. The flask, she says, is for afterwards."]],
		3: [["Lena", "from the brewery", "today_w", "", "She faced a basilisk with a tray last week. She's brought the tray."],
			["Grandmother Ela", "who remembers", "woman", "", "She can sew a sheep in four minutes. She has never said where she learned."]],
		"end": [["Grandmother Ela", "who remembers", "woman", "", "She has kept one scale. It makes a very good ashtray, she says, if anybody smoked."]]},
	"brewery": {
		1: [["Tadeusz", "master brewer", "brewer", "pl", "His father brewed here, and his grandfather. He talks to the kettles. They're the only ones who listen."],
			["Lena", "his apprentice", "today_w", "", "She found the old notebook behind a pipe. She has read it four times, and slept with the light on since."]],
		2: [["Lena", "his apprentice", "today_w", "", "\"It's only a hen,\" she says. \"A hen, with a snake. How bad can it be?\" She's holding a tray."]],
		"end": [["Tadeusz", "master brewer", "brewer", "pl", "He tasted it, and didn't say a word for a whole minute. Then he poured one for the kettles."]]},
	"pocket": {
		1: [["Captain Sowa", "of the castle", "trooper", "pl", "Five years ago he held this gate for one night. He's still here. So are four hundred others, and more of ours are behind the wire all round the town."]],
		"end": [["Captain Sowa", "of the castle", "trooper", "pl", "He has handed the castle's keys back to the museum. He kept one. He won't say which."]]},
}


static func here(level: String, stage: Variant) -> Array:
	return (OF.get(level, {}) as Dictionary).get(stage, [])
