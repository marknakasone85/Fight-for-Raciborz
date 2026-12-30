extends RefCounted
## What's said when you fall (asked, 30 December 2026: "you've achieved the greatest honour, you've died for Poland, but someone still needs to fight ... and then random quotes"): replay.gd _honour().
## QUOTES: [the words, who said them and when, from which year on]: only what's certain (Beck in the Sejm and the stones at Monte Cassino: the Institute of National Remembrance prints them). LINES are the game's own.
const NOWHERE := ["1981", "1983", "teams", "ages"]          # nobody dies there
const TITLE := "You have died for Poland"
const UNDER := "There is no greater honour. But someone still has to fight."
const MONSTERS := ["You have fallen", "It will make a very good story. But somebody has to live to tell it."]
const QUIET := ["You gave your life for others", "Some of them got away because of you. The rest still need somebody."]          # 1943
const QUOTES := [
	["Dulce et decorum est pro patria mori. It is sweet and right to die for one's country.", "Horace", 0],
	["Poland has not yet perished, so long as we still live.", "Józef Wybicki, 1797: the Polish anthem", 1797],
	["Let the living not lose hope. And when they must, let them go to their deaths one after another, like stones that God throws on the rampart.", "Juliusz Słowacki, \"My Testament\"", 1840],
	["For our freedom and yours.", "On the banners of Polish soldiers since 1831", 1831],
	["There is only one thing in the life of people, nations and states that is beyond price. That thing is honour.", "Józef Beck, 5 May 1939", 1939],
	["Passer-by, tell Poland that we fell faithful in her service.", "The Polish cemetery at Monte Cassino", 1944],
]
const LINES := ["The flag is still up. Somebody has to hold it.", "There'll be an empty chair at the table on Christmas Eve. There always is. It was always for you.", "Eight hundred years of people like you. That's why this town is still here.",
	"One more candle on All Saints' Day. And one more rifle to pick up.", "You held them just long enough.", "The ground here knows your name now.", "Your mother will be very proud. And then she'll be very angry.", "They'll sing about it. They'll get half of it wrong, and it'll still be a good song."]


static func pick(level: String, year: int, last: String) -> Array:
	var l: Array = LINES.map(func(s: String) -> Array: return [s, ""])
	if level in ["hunt", "beasts", "dragon", "brewery", "maze"]:
		l = [[LINES[7], ""], [LINES[4], ""], [LINES[6], ""]]
	else:
		for q: Array in QUOTES:
			if (year if year > 0 else 2026) >= int(q[2]):
				l.append([q[0], q[1]])
				l.append([q[0], q[1]])                       # (twice in the hat: real words more often than ours)
	if level == "1943":
		l = l.filter(func(q: Array) -> bool: return not q[0] in [LINES[6], LINES[7]])
	l = l.filter(func(q: Array) -> bool: return q[0] != last)
	return l.pick_random()
