extends RefCounted
## Numbers the whole game shares.

const GAME_VERSION := "0.9.21"
const NET_VERSION := "r25"          # change it when the messages between computers change
const MAX_PLAYERS := 4
## how hard their blows land, and how many of them come
## (asked: three that really differ.) hurt: how much a blow takes; many: how many of them come; hunger: how fast you get hungry (easy: never, eating only heals); heal: how much of
## your health comes back by itself; pay: gold for each of them. On hard a stage that's lost doesn't get easier (level.gd _hard()).
const DIFFICULTY := {"easy": {"hurt": 0.45, "many": 1.3, "hunger": 0.0, "heal": 1.0, "pay": 1.5}, "normal": {"hurt": 0.75, "many": 1.5, "hunger": 1.0, "heal": 0.7, "pay": 1.0},
	"hard": {"hurt": 1.15, "many": 1.9, "hunger": 1.6, "heal": 0.4, "pay": 0.8}}
const DIFFICULTY_SAYS := [["easy", "Easy", "You never get hungry, wounds heal by themselves, their blows hurt least, and they pay more. Plenty of them still come. Food still heals you."],
	["normal", "Normal", "You have to eat, wounds heal partly by themselves, and a stage you lose gets a little easier."],
	["hard", "Hard", "You get hungry quickly, blows hurt more, more of them come, gold is short, and a stage you lose stays as hard."]]
