extends RefCounted
## One thing hidden in every age of the story (asked: a collection of real objects, that teaches you something): level -> [what it is, when it's from, what's true about it]. In the game's order.
## Only what the sources agree on (December 2026): Wikipedia's pages on Racibórz, the mummy, the column on the Rynek, the Sobieski Oak and Nowiny Raciborskie, the ministry's list of traditional products, slaskie.travel
## on the brewery. Where a story's nicer than the truth, it says so. scripts/relics.gd makes them; they're found in the level (extras.gd) and stand in your house (rooms.gd).
const OF := {
	"fall": ["A beer mug from the castle brewery", "1858", "The castle's brewery burnt down in 1858 and was built again, with steam. It still stands in the castle, and Racibórz beer is on Poland's list of traditional products."],
	"allotment": ["A tin of sweets", "20th century", "Racibórz is a town of sweets. The Mieszko works carry on from two older factories, Ślązak and Raciborzanka, and they're named after a duke."],
	"1241": ["A silver penny", "13th century", "Racibórz struck its own coins in the Middle Ages. One of them has the word MILOST on it, and it's often called the first coin with a word in Polish."],
	"1648": ["A page of old music", "about 1260", "Gaude Mater Polonia was written in Latin in the 1200s by a Dominican, Wincenty of Kielcza. It was sung after battles and at coronations, and choirs all over Poland still sing it."],
	"maze": ["A page of the castle's books", "1567", "In 1567 somebody wrote down everything that belonged to the castle at Racibórz. The brewery's in it, long before the one that stands there now."],
	"1683": ["An acorn from the King's oak", "1683", "In the Łężczok reserve stands the Sobieski Oak. They say it was planted when the King rode to Vienna, but it's older than that: it was already about a hundred. He did stop in Racibórz."],
	"1794": ["A sculptor's chisel", "1727", "The column of Our Lady on the Rynek was carved by Johann Melchior Österreich between 1725 and 1727. A countess left money for it in her will, in thanks that the plague of 1715 had passed."],
	"haiti": ["A little painting of Our Lady", "1803", "Polish soldiers brought Our Lady of Częstochowa to Haiti, or so many people think. There's a spirit there, Ezili Dantor, who is painted with her face, and with the scars on it."],
	"1920": ["A label from a school cupboard", "1861", "Racibórz has an Egyptian mummy, about 2,800 years old: a young woman, Djed-Amunet-ius-ankh. Baron Rothschild gave her to the town's grammar school in the 1860s. You can visit her in the museum."],
	"1921": ["The Nowiny Raciborskie", "1889", "The town's Polish newspaper first came out in 1889. Its editor, Jan Karol Maćkowski, was taken to court fifteen times in five years. It stopped after the plebiscite of 1921, and came back in 1992."],
	"1943": ["The key to a house", "1943", "The Poles who got away from Volhynia couldn't go back. After the war many of them were sent west, to Silesia too. Some families still have the key to a house that isn't there."],
	"1945": ["A brick from the Rynek", "1945", "When the front had passed, about four in five of the houses round the column were in ruins. Our Lady stood in the middle of it. The Rynek you know was built round her again."],
	"1981": ["A resistor", "1981", "Under martial law people wore a small electrical resistor on their coats. In Polish it's called an opornik, and opór means resistance. You could be stopped for wearing one."],
	"1983": ["A pilgrim's badge", "1983", "On 21 June 1983 John Paul II came to St Anne's Mountain, not far from Racibórz, and hundreds of thousands of Silesians came to pray with him. In the game he comes to Racibórz itself. He didn't."],
	"grom": ["A paratrooper's badge", "1941", "A diving eagle with a wreath in its claws. More than three hundred Cichociemni, the Silent Unseen, jumped into occupied Poland to fight for it, and over a hundred of them died. GROM has carried their name and their traditions since 1995."],
	"pocket": ["The town's old seal", "Middle Ages", "Half an eagle and half a wheel: those are the arms of Racibórz. They've outlived every army that ever marched in here."],
}


static func found() -> Dictionary:
	return Profile.data["relics"]


static func count() -> int:
	return OF.keys().filter(func(k: String) -> bool: return found().has(k)).size()
