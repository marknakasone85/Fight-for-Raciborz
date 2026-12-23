extends RefCounted
## Who comes in which level (folk.gd ahead(): made while the town loads). Written from the levels themselves by tools/kinds.py: run it after giving a level somebody new.
const OF := {
	"1241": ["man", "woman", "smith", "monk", "raider", "archer", "heavy", "rider", "chief", "guard", "bowman", "captain", "utopek"],
	"1648": ["man", "woman", "guard", "cossack", "musketeer", "ataman", "tatar", "hajduk", "priest", "colonel"],
	"1683": ["man", "woman", "smith", "captain", "hajduk", "janissary", "akinji", "sipahi", "pasha", "king", "hussar"],
	"1794": ["man", "woman", "smith", "grenadier", "prussian", "kosynier"],
	"1920": ["man", "woman", "bolshevik", "legion"],
	"1921": ["woman", "freikorps", "insurgent"],
	"1943": ["man", "woman", "priest", "partisan", "upa", "kruk"],
	"1945": ["man", "woman", "priest", "wehr", "soviet", "partisan"],
	"1981": ["today", "today_w", "priest", "zomo", "striker"],
	"1983": ["today", "today_w", "priest", "zomo", "colonel", "pope", "striker"],
	"allotment": ["man", "woman", "today", "today_w", "soldier", "trooper"],
	"beasts": ["woman", "today", "utopek", "witch", "babajaga"],
	"brewery": ["today_w", "skrzat", "brewer"],
	"dragon": ["woman", "today", "today_w", "utopek"],
	"fall": ["man", "woman", "today", "today_w", "soldier", "trooper", "priest"],
	"haiti": ["french", "francais", "frofficer", "polonais", "indigene", "maroon", "capois", "hman", "hwoman"],
	"hunt": ["woman", "utopek", "strzyga", "poludnica"],
	"maze": ["man", "woman", "monk", "cossack", "musketeer", "ataman", "tatar", "hajduk"],
	"pocket": ["man", "woman", "soldier", "trooper", "ally", "hero", "leader", "pmuk", "pmjp"],
	"teams": ["soldier"],
}
