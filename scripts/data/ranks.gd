extends RefCounted
## Loyalty to Poland (asked): points for the invaders you stop and the missions you finish, kept from level to level (Profile.data["loyalty"]). Each rank makes you
## tougher: 10 more health. [points needed, name]

const RANKS := [[0, "Volunteer"], [25, "Defender"], [75, "Guardian"], [160, "Veteran"], [300, "Hero of Racibórz"]]
const MORE := 10.0


static func rank(points: int) -> int:
	var n := 0
	for i in RANKS.size():
		if points >= int(RANKS[i][0]):
			n = i
	return n


static func health(points: int) -> float:
	return 100.0 + MORE * rank(points)


## How far to the next one, 0 to 1 (1: there's nothing higher)
static func way(points: int) -> float:
	var n := rank(points)
	if n + 1 >= RANKS.size():
		return 1.0
	return float(points - int(RANKS[n][0])) / float(int(RANKS[n + 1][0]) - int(RANKS[n][0]))
