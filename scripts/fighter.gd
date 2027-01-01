extends CharacterBody3D
## Anybody in a level who isn't a player: Mongols, the drowned, guards, townspeople. The host thinks for them; on a
## friend's computer they only show where the host says they are.

const Folk := preload("res://scripts/folk.gd")
## how: cut, stab, claw, bow. armour: how much of a cut gets through. gold: what they're worth
const KINDS := {
	"raider": {"side": 1, "hp": 70, "speed": 3.7, "dmg": 11, "reach": 1.9, "every": 1.35, "how": "cut", "gold": 2, "wind": 0.55},
	"archer": {"side": 1, "hp": 45, "speed": 3.3, "dmg": 9, "reach": 34.0, "every": 3.4, "how": "bow", "gold": 2},
	"heavy": {"side": 1, "hp": 130, "speed": 2.8, "dmg": 20, "reach": 2.1, "every": 1.9, "how": "cut", "gold": 4, "armour": 0.55, "wind": 0.75},
	"rider": {"side": 1, "hp": 90, "speed": 8.2, "dmg": 17, "reach": 2.5, "every": 1.6, "how": "stab", "gold": 4},
	"utopek": {"side": 1, "hp": 80, "speed": 1.45, "dmg": 13, "reach": 1.7, "every": 1.8, "how": "claw", "gold": 1, "wind": 0.8},
	"chief": {"side": 1, "hp": 100, "speed": 4.5, "dmg": 30, "reach": 2.6, "every": 1.8, "how": "cut", "gold": 25},
	"guard": {"side": 0, "hp": 190, "speed": 3.5, "dmg": 26, "reach": 2.7, "every": 1.3, "how": "stab", "gold": 0, "wind": 0.45},
	"bowman": {"side": 0, "hp": 110, "speed": 3.2, "dmg": 22, "reach": 44.0, "every": 2.9, "how": "bow", "gold": 0},
	"captain": {"side": 0, "hp": 400, "speed": 3.4, "dmg": 34, "reach": 2.3, "every": 1.0, "how": "cut", "gold": 0, "armour": 0.6},
	"ram": {"side": 1, "hp": 600, "speed": 1.15, "dmg": 130, "reach": 3.0, "every": 4.2, "how": "ram", "gold": 0},
	"horse": {"side": 0, "hp": 9999, "speed": 2.0, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"cart": {"side": 0, "hp": 9999, "speed": 2.0, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"man": {"side": 0, "hp": 45, "speed": 3.7, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"woman": {"side": 0, "hp": 45, "speed": 3.6, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	# ---- today (2027): soldiers of three armies (marks.gd), their scout car, the Polish rear guard, a priest
	"soldier": {"side": 1, "hp": 85, "speed": 3.9, "dmg": 9, "reach": 55.0, "every": 1.6, "how": "gun", "gold": 4},
	"scout": {"side": 1, "hp": 900, "speed": 6.0, "dmg": 7, "reach": 75.0, "every": 2.8, "how": "mg", "gold": 30, "armour": 0.3},
	"trooper": {"side": 0, "hp": 170, "speed": 3.8, "dmg": 16, "reach": 60.0, "every": 1.5, "how": "gun", "gold": 0},
	"priest": {"side": 0, "hp": 60, "speed": 2.5, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	# ---- 2032 (phase 9): their machines; our heroes and allies
	"drone": {"side": 1, "hp": 40, "speed": 8.0, "dmg": 6, "reach": 45.0, "every": 2.0, "how": "gun", "gold": 6},
	"robot": {"side": 1, "hp": 520, "speed": 2.2, "dmg": 8, "reach": 60.0, "every": 2.4, "how": "mg", "gold": 20, "armour": 0.35},
	"hero": {"side": 0, "hp": 6000, "speed": 7.0, "dmg": 140, "reach": 2.6, "every": 0.75, "how": "punch", "gold": 0, "wind": 0.2},
	"leader": {"side": 0, "hp": 4000, "speed": 4.0, "dmg": 26, "reach": 60.0, "every": 1.1, "how": "gun", "gold": 0},
	"pmuk": {"side": 0, "hp": 3000, "speed": 4.2, "dmg": 30, "reach": 45.0, "every": 0.8, "how": "gun", "gold": 0, "sound": "pistol"},
	"pmjp": {"side": 0, "hp": 3000, "speed": 4.0, "dmg": 30, "reach": 45.0, "every": 0.85, "how": "gun", "gold": 0, "sound": "pistol"},
	"ally": {"side": 0, "hp": 220, "speed": 3.9, "dmg": 16, "reach": 60.0, "every": 1.4, "how": "gun", "gold": 0},
	# ---- the monster hunt: Polish monsters out of the old stories
	"strzyga": {"side": 1, "hp": 400, "speed": 6.2, "dmg": 13, "reach": 2.2, "every": 1.15, "how": "claw", "gold": 40, "wind": 0.35},
	"poludnica": {"side": 1, "hp": 700, "speed": 5.2, "dmg": 30, "reach": 3.3, "every": 1.4, "how": "cut", "gold": 80, "wind": 0.5},
	# ---- the beasts (level_beasts.gd) and the brewery (level_brewery.gd): bodies in creature.gd
	"mothman": {"side": 1, "hp": 900, "speed": 10.0, "dmg": 20, "reach": 2.6, "every": 5.0, "how": "claw", "gold": 60, "wind": 0.4},
	"witch": {"side": 1, "hp": 150, "speed": 7.5, "dmg": 9, "reach": 48.0, "every": 2.8, "how": "gun", "gold": 15, "sound": "hex"},
	"babajaga": {"side": 1, "hp": 950, "speed": 5.8, "dmg": 26, "reach": 3.2, "every": 1.5, "how": "cut", "gold": 80, "wind": 0.6},
	"bigfoot": {"side": 1, "hp": 1100, "speed": 5.4, "dmg": 27, "reach": 2.9, "every": 1.7, "how": "claw", "gold": 60, "wind": 0.65},
	"bear": {"side": 1, "hp": 420, "speed": 6.4, "dmg": 20, "reach": 2.5, "every": 1.6, "how": "claw", "gold": 12, "wind": 0.55},
	"wolf": {"side": 1, "hp": 45, "speed": 6.8, "dmg": 8, "reach": 1.9, "every": 1.3, "how": "claw", "gold": 2, "wind": 0.35},
	"skrzat": {"side": 1, "hp": 30, "speed": 5.0, "dmg": 5, "reach": 1.6, "every": 1.2, "how": "claw", "gold": 2, "wind": 0.3},
	"basilisk": {"side": 1, "hp": 900, "speed": 3.6, "dmg": 46, "reach": 17.0, "every": 4.2, "how": "gaze", "gold": 80, "wind": 1.5, "armour": 0.35},
	# ---- the dragon (level_dragon.gd)
	"leszy": {"side": 1, "hp": 1000, "speed": 4.0, "dmg": 26, "reach": 3.4, "every": 1.9, "how": "claw", "gold": 60, "wind": 0.75, "armour": 0.7},
	"bies": {"side": 1, "hp": 650, "speed": 4.6, "dmg": 10, "reach": 36.0, "every": 2.3, "how": "gun", "gold": 60, "sound": "hex"},
	"smok": {"side": 1, "hp": 60000, "speed": 4.5, "dmg": 7, "reach": 11.5, "every": 4.6, "how": "fire", "gold": 150, "wind": 1.15, "armour": 0.05},
	"leszyfriend": {"side": 0, "hp": 9999, "speed": 2.4, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"mothgone": {"side": 0, "hp": 9999, "speed": 12.0, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},          # the moth man once he's had enough: up and away
	"bigfriend": {"side": 0, "hp": 9999, "speed": 2.6, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},          # and the big one, once somebody has fed him
	# ---- 1648 (phase 2): Khmelnytsky's Cossacks, their musketeers, the Tatar horse archers who rode with them, their colonel; Polish hajduks
	"cossack": {"side": 1, "hp": 85, "speed": 3.9, "dmg": 13, "reach": 2.1, "every": 1.2, "how": "cut", "gold": 3, "wind": 0.5},
	"musketeer": {"side": 1, "hp": 60, "speed": 3.5, "dmg": 24, "reach": 60.0, "every": 7.0, "how": "gun", "gold": 3, "sound": "musket"},
	"tatar": {"side": 1, "hp": 80, "speed": 7.6, "dmg": 9, "reach": 36.0, "every": 2.6, "how": "bow", "gold": 4},
	"ataman": {"side": 1, "hp": 700, "speed": 4.2, "dmg": 24, "reach": 2.4, "every": 1.3, "how": "cut", "gold": 40, "armour": 0.3, "wind": 0.5},
	"hajduk": {"side": 0, "hp": 200, "speed": 3.6, "dmg": 30, "reach": 70.0, "every": 5.0, "how": "gun", "gold": 0, "sound": "musket"},
	# ---- 1683: the Sultan's army, and the winged hussars
	"janissary": {"side": 1, "hp": 80, "speed": 3.5, "dmg": 22, "reach": 58.0, "every": 6.5, "how": "gun", "gold": 3, "sound": "musket"},
	"akinji": {"side": 1, "hp": 85, "speed": 4.1, "dmg": 13, "reach": 2.1, "every": 1.15, "how": "cut", "gold": 3, "wind": 0.5},
	"sipahi": {"side": 1, "hp": 95, "speed": 8.0, "dmg": 16, "reach": 2.6, "every": 1.6, "how": "stab", "gold": 5},
	"pasha": {"side": 1, "hp": 650, "speed": 4.0, "dmg": 26, "reach": 2.4, "every": 1.3, "how": "cut", "gold": 50, "armour": 0.35, "wind": 0.5},
	"hussar": {"side": 0, "hp": 420, "speed": 8.6, "dmg": 95, "reach": 3.6, "every": 1.2, "how": "stab", "gold": 0},
	# ---- 1794: the Tsarina's grenadiers, the King of Prussia's men, and the scythemen
	"grenadier": {"side": 1, "hp": 85, "speed": 3.5, "dmg": 22, "reach": 60.0, "every": 6.0, "how": "gun", "gold": 3, "sound": "musket"},
	"prussian": {"side": 1, "hp": 80, "speed": 3.6, "dmg": 20, "reach": 62.0, "every": 5.2, "how": "gun", "gold": 3, "sound": "musket"},
	"kosynier": {"side": 0, "hp": 190, "speed": 4.2, "dmg": 48, "reach": 3.1, "every": 1.5, "how": "cut", "gold": 0, "wind": 0.45},
	# ---- Saint-Domingue, 1802 and 1803: the French, the Polish Legions, the Haitians' own army and the people of the hills
	"french": {"side": 1, "hp": 80, "speed": 3.6, "dmg": 20, "reach": 60.0, "every": 5.4, "how": "gun", "gold": 3, "sound": "musket"},
	"francais": {"side": 0, "hp": 200, "speed": 3.4, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},          # (while they're still on your side)
	"frofficer": {"side": 1, "hp": 520, "speed": 4.1, "dmg": 22, "reach": 2.4, "every": 1.2, "how": "cut", "gold": 40, "armour": 0.25, "wind": 0.5},
	"polonais": {"side": 0, "hp": 200, "speed": 3.7, "dmg": 28, "reach": 64.0, "every": 4.6, "how": "gun", "gold": 0, "sound": "musket"},
	"indigene": {"side": 0, "hp": 190, "speed": 3.9, "dmg": 28, "reach": 64.0, "every": 4.4, "how": "gun", "gold": 0, "sound": "musket"},
	"maroon": {"side": 0, "hp": 190, "speed": 4.4, "dmg": 44, "reach": 2.3, "every": 1.1, "how": "cut", "gold": 0, "wind": 0.35},
	"capois": {"side": 0, "hp": 6000, "speed": 4.3, "dmg": 60, "reach": 2.5, "every": 0.9, "how": "cut", "gold": 0, "wind": 0.3},
	"hman": {"side": 0, "hp": 70, "speed": 3.8, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"hwoman": {"side": 0, "hp": 70, "speed": 3.8, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	# ---- 1920 and 1921
	"bolshevik": {"side": 1, "hp": 75, "speed": 3.8, "dmg": 11, "reach": 58.0, "every": 2.6, "how": "gun", "gold": 3},
	"legion": {"side": 0, "hp": 190, "speed": 3.8, "dmg": 26, "reach": 64.0, "every": 2.4, "how": "gun", "gold": 0},
	"freikorps": {"side": 1, "hp": 80, "speed": 3.8, "dmg": 11, "reach": 60.0, "every": 2.4, "how": "gun", "gold": 3},
	"insurgent": {"side": 0, "hp": 180, "speed": 3.9, "dmg": 26, "reach": 62.0, "every": 2.4, "how": "gun", "gold": 0},
	# ---- the Second World War: both armies, and the underground
	"wehr": {"side": 1, "hp": 85, "speed": 3.9, "dmg": 11, "reach": 60.0, "every": 2.2, "how": "gun", "gold": 4},
	"soviet": {"side": 1, "hp": 85, "speed": 4.0, "dmg": 10, "reach": 55.0, "every": 2.0, "how": "gun", "gold": 4},
	"partisan": {"side": 0, "hp": 180, "speed": 4.1, "dmg": 17, "reach": 50.0, "every": 1.3, "how": "gun", "gold": 0},
	# ---- Volhynia, 1943: the armed bands of Bandera's movement, and their leader (made up)
	"upa": {"side": 1, "hp": 80, "speed": 3.9, "dmg": 11, "reach": 55.0, "every": 2.2, "how": "gun", "gold": 3},
	"kruk": {"side": 1, "hp": 620, "speed": 4.0, "dmg": 12, "reach": 48.0, "every": 1.1, "how": "gun", "gold": 40, "armour": 0.2},
	# ---- 1981: the riot police, and the strikers. Nobody dies here: they go down and are dragged away
	# ---- GROM and its allies, 1994 to 2013 (level_grom.gd), and who they meet: a tyrant's guards, kidnappers, an accused man's bodyguards
	"operator": {"side": 0, "hp": 240, "speed": 4.1, "dmg": 20, "reach": 60.0, "every": 1.2, "how": "gun", "gold": 0},
	"seal": {"side": 0, "hp": 230, "speed": 4.0, "dmg": 20, "reach": 62.0, "every": 1.3, "how": "gun", "gold": 0},
	"marine": {"side": 0, "hp": 200, "speed": 3.9, "dmg": 18, "reach": 62.0, "every": 1.4, "how": "gun", "gold": 0},
	"guardsman": {"side": 1, "hp": 85, "speed": 3.8, "dmg": 9, "reach": 55.0, "every": 1.8, "how": "gun", "gold": 4},
	"gunman": {"side": 1, "hp": 80, "speed": 4.0, "dmg": 9, "reach": 55.0, "every": 1.9, "how": "gun", "gold": 4},
	"bodyguard": {"side": 1, "hp": 60, "speed": 4.0, "dmg": 6, "reach": 40.0, "every": 1.4, "how": "gun", "gold": 3, "sound": "pistol"},
	"kingpin": {"side": 1, "hp": 560, "speed": 3.9, "dmg": 11, "reach": 50.0, "every": 1.1, "how": "gun", "gold": 40, "armour": 0.25},
	"zomo": {"side": 1, "hp": 75, "speed": 3.7, "dmg": 8, "reach": 1.9, "every": 1.3, "how": "cut", "gold": 2, "wind": 0.55},
	"colonel": {"side": 1, "hp": 520, "speed": 3.9, "dmg": 14, "reach": 2.0, "every": 1.1, "how": "cut", "gold": 40, "armour": 0.2, "wind": 0.5},
	"pope": {"side": 0, "hp": 9000, "speed": 2.4, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},          # (1983: nobody on either side raises a hand to him: level_1983.gd)
	"striker": {"side": 0, "hp": 170, "speed": 3.8, "dmg": 18, "reach": 1.8, "every": 1.1, "how": "punch", "gold": 0, "wind": 0.35},
	# ---- wheels and guns
	"armcar": {"side": 1, "hp": 700, "speed": 5.0, "dmg": 7, "reach": 70.0, "every": 2.8, "how": "mg", "gold": 30, "armour": 0.3},
	"tank": {"side": 1, "hp": 1100, "speed": 3.2, "dmg": 9, "reach": 75.0, "every": 2.6, "how": "mg", "gold": 50, "armour": 0.12},
	"hydrant": {"side": 1, "hp": 450, "speed": 3.4, "dmg": 3, "reach": 30.0, "every": 2.4, "how": "mg", "gold": 20, "armour": 0.5, "sound": "splash"},
	"today": {"side": 0, "hp": 60, "speed": 3.4, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"today_w": {"side": 0, "hp": 60, "speed": 3.3, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"deer": {"side": 0, "hp": 9999, "speed": 6.5, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"goat": {"side": 0, "hp": 9999, "speed": 3.0, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 0},
	"fieldgun": {"side": 1, "hp": 420, "speed": 0.0, "dmg": 0, "reach": 0.0, "every": 9.0, "how": "", "gold": 15, "armour": 0.4},
}
const NAMES := ["operator", "seal", "marine", "guardsman", "gunman", "bodyguard", "kingpin", "raider", "archer", "heavy", "rider", "utopek", "chief", "guard", "bowman", "captain", "man", "woman", "ram", "horse", "cart", "soldier", "scout", "trooper", "priest",
	"drone", "robot", "hero", "leader", "ally", "strzyga", "poludnica", "cossack", "musketeer", "tatar", "ataman", "hajduk",
	"janissary", "akinji", "sipahi", "pasha", "hussar", "grenadier", "prussian", "kosynier", "bolshevik", "legion", "freikorps", "insurgent", "wehr", "soviet", "partisan", "zomo", "striker", "armcar", "tank", "hydrant", "fieldgun", "today", "today_w", "deer", "goat", "french", "frofficer", "polonais", "indigene", "maroon", "capois", "hman", "hwoman", "francais", "upa", "kruk", "colonel", "pope", "pmuk", "pmjp", "mothman", "witch", "babajaga", "bigfoot", "bear", "wolf", "skrzat", "basilisk", "mothgone", "bigfriend", "leszy", "leszyfriend", "bies", "smok"]
const BEASTS := ["deer", "goat"]                                              # nobody's enemy
const MACHINES := ["ram", "horse", "cart", "scout", "drone", "robot", "armcar", "tank", "armcar", "tank", "hydrant", "fieldgun", "deer", "goat"]

const WHEELS := ["scout", "armcar", "tank", "hydrant"]                        # they drive, and burn where they stop
const SOFT := ["zomo", "hydrant", "striker", "colonel", "pope"]                                  # 1981: no blood, nobody blown apart
const HORSEMEN := ["rider", "sipahi", "hussar"]                               # they ride through you, turn, and come again
const QUIET := ["guardsman", "gunman", "bodyguard", "janissary", "soldier", "scout", "wehr", "soviet", "freikorps", "bolshevik", "zomo", "armcar", "tank", "hydrant", "fieldgun", "grenadier", "prussian", "french", "upa"]
const FLIES := 14.0                # how high a drone keeps

const CREATURES := ["mothman", "bigfoot", "bear", "wolf", "basilisk", "mothgone", "bigfriend", "leszy", "leszyfriend", "bies", "smok"]          # creature.gd
const FLYERS := ["mothman", "witch"]
const Creature := preload("res://scripts/creature.gd")
const WILD := ["utopek", "strzyga", "poludnica", "mothman", "witch", "babajaga", "bigfoot", "bear", "wolf", "skrzat", "basilisk", "leszy", "bies", "smok", "deer", "goat"]                  # these just come at you

var level: Node
var id := 0                       # below zero, so it can't be mistaken for a player
var kind := ""
var d := {}
var hp := 100.0
var down := false
var puppet := false
const Machines := preload("res://scripts/machines.gd")
var machine: Node3D               # what drives, walks on iron legs or flies on rotors (machines.gd)
var _yaw_was := 0.0
var folk: Folk
var beast: Node3D                 # what it looks like, if it isn't shaped like us (creature.gd)
var _fly := 0.0                   # how high it's flying just now
var _dive := 0.0                  # coming down at you: seconds left
var _air_side := 1.0
var post := Vector3.INF           # where a guard belongs; where a townsperson is going
var hunt := true                  # goes looking for somebody, however far
var fleeing := false
var task := Vector3.INF           # in a squad (squads.gd): where to be just now
var task_look := Vector3.INF      # and which way to look there
var task_t := 0.0                 # until when
var alert := 0.0                  # one of theirs who keeps to his place: somebody's shooting at them, for this long yet
var busy := false                 # there's somebody to fight
var banner := ""                  # the flag he carries (marks.gd's names)
var _pole: Node3D
var _sail: Node3D                 # the cloth on it: the wind always blows so that you can see whose it is
const Tag := preload("res://scripts/nametag.gd")
var tag: Node3D
var _lift := 0.0                  # the leader with the wings: how high he's gliding
var _backed := 0.0                # how long an archer has been backing away from you
var target := 0
var seen := 0.0                   # a friend's computer: when the host last spoke of them
var yaw := 0.0
var speed_now := 0.0
var _net := Vector3.ZERO
var _path := PackedVector3Array()
var _i := 0
var _path_t := 0.0
var _path_to := Vector3.INF
var _look_t := 0.0
var _cool := 0.0
var _wind := 0.0
var _wind_at := 0
var _over := Vector3.INF          # a rider: where the charge ends
var _voice := 0.0
var _hoof := 0.0
var _stuck := 0.0
var _last := Vector3.ZERO
var _apart := Vector3.ZERO
var _side := 1.0                  # which way to circle
var _held := 0.0                  # a hit holds them still for a moment
var _round := Vector3.INF         # tactics (asked): on the way round to your side
var _round_t := 0.0
var _round_for := 0
var _cover := Vector3.INF         # behind a corner between shots
var _cover_t := 0.0
var _fired := 0
var _aim := 0.0                   # a marksman: how long he's had somebody in his sights
var _stand := Vector3.INF         # somebody's up a tower: where I can see them from
var _stand_t := 0.0
var _box: CollisionShape3D
var _knelt := false               # down on one knee (folk.gd): lower to hit, too
var _spit := 0.0                  # the dragon: seconds of fire left
var _blink_t := 3.0               # the bies: until he's somewhere else
var slow := 0.0                   # caught in iron garlic: slower for a while


func setup(l: Node, i: int, k: String, at: Vector3, is_puppet: bool) -> void:
	level = l
	id = i
	kind = k
	d = KINDS[k]
	hp = d["hp"]
	puppet = is_puppet
	name = "F%d" % absi(i)
	collision_layer = 4
	collision_mask = 0
	folk = Folk.new()
	folk.setup(k if not k in MACHINES else "man", absi(i), level.army(i) if k == "soldier" else "")
	if Tag.TAGS.has(k):                 # somebody with a name: over their head
		tag = Tag.new()
		tag.setup(k, int(d["side"]) == 1)
		add_child(tag)
		tag.position.y = (2.35 if not folk.riding else 3.0) + (0.35 if k == "hero" else 0.0)
	if k in ["horse", "cart"]:          # waiting for somebody to get on
		folk.only_horse()
		if k == "cart":
			folk.add_wagon(Color(0.66, 0.56, 0.36))
	if k == "ram":
		folk._body.visible = false
		folk.add_child(l.town.era.ram_mesh())
	if k == "drone":
		folk._body.visible = false
		machine = preload("res://scripts/war_town.gd").drone()
		folk.add_child(machine)
		Sfx.burn(self, "drone", 90.0, -4.0)
	if k == "robot":
		folk._body.visible = false
		machine = Machines.make("robot")
		folk.add_child(machine)
	if k in CREATURES:
		folk._body.visible = false
		beast = Creature.new()
		beast.setup({"mothgone": "mothman", "bigfriend": "bigfoot", "leszyfriend": "leszy"}.get(k, k), absi(i))
		folk.add_child(beast)
	if k == "witch":                    # on her broom
		folk.add_child(Folk.broom())
	if k == "babajaga":                 # in her mortar
		folk.add_child(Folk.mortar())
	if k in BEASTS:
		folk._body.visible = false
		folk.add_child(Folk.beast(k))
	if k in WHEELS or k == "fieldgun":
		folk._body.visible = false
		machine = Machines.make(k, level.army(i) if k == "scout" else ("kaiser" if level.NAME == "1921" else "red") if k == "armcar" else "")
		folk.add_child(machine)
		if k in WHEELS:
			Sfx.burn(self, "tankengine" if k == "tank" else "engine", 150.0 if k == "tank" else 110.0, -1.0)
	add_child(folk)
	var cs := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.62 if folk.riding else (1.05 if k in WHEELS or k in ["robot", "fieldgun"] else (0.7 if k == "drone" else 0.38))
	c.height = 2.35 if folk.riding else (2.2 if k in WHEELS else (3.2 if k == "robot" else (1.4 if k == "drone" else 1.85)))
	if beast:
		c.radius = Creature.SIZE[beast.kind][1]
		c.height = maxf(Creature.SIZE[beast.kind][0], c.radius * 2.0)
	elif k == "skrzat":
		c.radius = 0.32
		c.height = 1.1
	cs.shape = c
	cs.position.y = c.height * 0.5
	add_child(cs)
	_box = cs
	position = at
	_net = at
	_last = at
	_voice = randf_range(1.0, 7.0)
	_cool = randf_range(0.2, 0.9)
	if d["side"] == 1:
		add_to_group("target")


## Up on a roof with a rifle: he stays there, and what he hits he hits hard
func perch(near: Vector2) -> void:
	set_meta("perch", true)
	hunt = false
	post = global_position
	d = d.duplicate()
	d["reach"] = 170.0
	d["every"] = 5.0
	d["dmg"] = 30
	hp = 60.0
	yaw = atan2(global_position.x - near.x, global_position.z - near.y)
	_cool = randf_range(3.0, 6.0)


## He looks for somebody in the open, takes aim (you see the sun on his glass), and fires if they're still there
func _perched(dt: float) -> void:
	speed_now = 0.0
	var to: Vector3 = level.place_of(target) if target != 0 else Vector3.INF
	if _aim > 0.0:
		if to == Vector3.INF or not level.sees(heart() + Vector3.UP * 0.3, to + Vector3.UP * 1.45):          # (gone behind something: he waits)
			_aim = 0.0
			_cool = randf_range(1.2, 2.4)
			return
		_turn(to - global_position, dt, 6.0)
		_aim -= dt
		if _aim <= 0.0:
			_cool = float(d["every"]) * randf_range(0.8, 1.3)
			level.acted(id, "gun")
			level.snipe(self, target)
		return
	if _look_t <= 0.0:
		_look_t = 0.4
		target = 0
		var far := float(d["reach"])
		for k: int in level.standing():
			var p: Vector3 = level.place_of(k)
			if p.distance_to(global_position) < far and level.sees(heart() + Vector3.UP * 0.3, p + Vector3.UP * 1.45):
				far = p.distance_to(global_position)
				target = k
	if to != Vector3.INF:
		_turn(to - global_position, dt, 4.0)
		if _cool <= 0.0 and level.sees(heart() + Vector3.UP * 0.3, to + Vector3.UP * 1.45):
			_aim = 2.5
			level.acted(id, "glint")
			level.warn_of(target)


## The sun, or a street lamp, on the glass of his telescope: a star that grows until he fires
func _glint() -> void:
	level.sound("glint", heart(), 4.0)
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(3.4, 3.4)
	var t := StandardMaterial3D.new()
	t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	t.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	t.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	t.billboard_keep_scale = true
	t.disable_fog = true
	t.albedo_texture = _star()
	t.albedo_color = Color(1.6, 1.5, 1.25)
	q.material = t
	m.mesh = q
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.position = Vector3(0.1, 1.62, -0.65)
	m.scale = Vector3.ONE * 0.15
	var w := m.create_tween()
	w.tween_property(m, "scale", Vector3.ONE * 0.7, 0.35)
	w.tween_property(m, "scale", Vector3.ONE * 0.35, 0.3)
	w.tween_property(m, "scale", Vector3.ONE * 1.25, 1.75).set_ease(Tween.EASE_IN)
	w.tween_callback(m.queue_free)


static var _star_pic: ImageTexture
static func _star() -> ImageTexture:
	if _star_pic == null:
		var im := Image.create(96, 96, false, Image.FORMAT_RGBA8)
		for y in 96:
			for x in 96:
				var p := Vector2(x - 47.5, y - 47.5) / 48.0
				var a := exp(-p.length_squared() * 60.0) + 0.75 * exp(-absf(p.y) * 60.0) * maxf(0.0, 1.0 - absf(p.x)) + 0.45 * exp(-absf(p.x) * 70.0) * maxf(0.0, 1.0 - absf(p.y) * 1.5) + 0.22 * exp(-p.length_squared() * 9.0)
				im.set_pixel(x, y, Color(1, 1, 1, clampf(a * smoothstep(1.0, 0.7, maxf(absf(p.x), absf(p.y))), 0.0, 1.0)))
		_star_pic = ImageTexture.create_from_image(im)
	return _star_pic


func heart() -> Vector3:
	if kind in WHEELS or kind in ["ram", "fieldgun"]:
		return global_position + Vector3.UP * 1.3
	if kind == "robot":
		return global_position + Vector3.UP * 2.0
	if kind == "drone":
		return global_position + Vector3.UP * 0.7
	if beast:
		return global_position + Vector3.UP * float(Creature.SIZE[beast.kind][2])
	if kind == "skrzat":
		return global_position + Vector3.UP * 0.6
	return global_position + Vector3.UP * (1.7 if folk.riding else 1.15)


## Somebody on this computer has hit them: the host decides
func hit(arm: int, from: Vector3, at := Vector3.ZERO) -> void:
	if not down:
		var head_y: float = 2.05 if folk.riding else (2.6 if kind == "robot" else (99.0 if kind in WHEELS or kind in ["drone", "fieldgun"] else (1.48 if not _knelt else 1.12)))
		if beast:
			head_y = Creature.SIZE[beast.kind][3]
		elif kind == "skrzat":
			head_y = 0.78
		level.strike(id, arm, from, at != Vector3.ZERO and at.y > global_position.y + head_y)


## Where a gun's shot comes from
func muzzle() -> Vector3:
	if kind in WHEELS:
		return global_position + Vector3.UP * 2.35 + global_basis * Vector3(0, 0, -1.3)
	if kind in ["robot", "drone"]:
		return heart() + global_basis * Vector3(0, -0.2, -0.9)
	return heart() + Vector3.UP * 0.3 + global_basis * Vector3(0.1, 0, -0.6)


## Where you see it come from: the end of his barrel, once he has it up (what he can hit is settled from muzzle(): a barrel round a corner sees more than he does)
func barrel() -> Vector3:
	var t: Vector3 = folk.tip() if folk != null and not kind in MACHINES and not kind in WHEELS else Vector3.INF
	return t if t != Vector3.INF else muzzle()


func fall(dir: Vector3) -> void:
	if down:
		return
	down = true
	collision_layer = 0
	remove_from_group("target")
	if kind in WHEELS or kind in ["robot", "fieldgun"]:        # it burns where it stops
		level.wreck(self, dir)
		return
	if kind == "drone":                   # it falls out of the sky
		level.sound("blast", heart(), -6.0)
		var fx: Node = level.town.fx
		if fx != null:                                         # hit, spinning down in a trail of smoke, and up it goes
			fx._exp_air(heart(), 0.6, fx._q)
		var ground: float = level.town.floor_at(global_position.x, global_position.z)
		var from_y := global_position.y
		var fall := create_tween()
		fall.tween_method(func(k: float) -> void:
			global_position.y = lerpf(from_y, ground + 0.12, k * k)
			if machine:
				machine.rotation = Vector3(sin(k * 9.0) * 0.6, k * 11.0, k * 0.7)
			if fx != null:
				fx.cloud(heart(), Color(0.12, 0.11, 0.11), 3), 0.0, 1.0, 0.9)
		fall.tween_callback(func() -> void:
			level.sound("scrap", global_position, 2.0)
			if machine:
				Machines.burnt(machine)
			if fx != null:
				fx.blast(global_position, 0.9)
				fx.burn(global_position, 0.7, 9.0))
		fall.tween_interval(9.0)
		fall.tween_callback(queue_free)
		return
	if is_instance_valid(tag):
		tag.queue_free()
	if global_position.y - level.town.floor_at(global_position.x, global_position.z) > 4.0 and not kind in FLYERS and not kind in MACHINES:          # off the roof he was lying on
		var out := -global_basis.z
		out = Vector3(out.x, 0, out.z).normalized()
		var from := global_position
		var over := 3.0
		while over < 14.0 and level.town.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from + out * over + Vector3.UP * 0.5, Vector3(from.x + out.x * over, level.town.floor_at(from.x + out.x * over, from.z + out.z * over) + 1.0, from.z + out.z * over), 1)).size() > 0:
			over += 1.0
		var ground := Vector3(from.x + out.x * over, level.town.floor_at(from.x + out.x * over, from.z + out.z * over), from.z + out.z * over)
		var secs := 0.35 + sqrt(maxf(1.0, from.y - ground.y) * 2.0 / 9.8)
		var t2 := create_tween()
		t2.tween_method(func(k: float) -> void: global_position = Vector3(lerpf(from.x, ground.x, k), lerpf(from.y, ground.y, k * k) + 0.7 * sin(PI * minf(1.0, k * 2.5)) * (1.0 - k), lerpf(from.z, ground.z, k)), 0.0, 1.0, secs)
		t2.tween_callback(func() -> void: level.sound("thunk", global_position, 3.0))
	if _fly > 0.3:                        # out of the air first
		create_tween().tween_property(self, "global_position:y", level.town.floor_at(global_position.x, global_position.z), 0.55).set_ease(Tween.EASE_IN)
	if beast and beast.kind == "smok" and beast._full > 0.0:          # as in the story
		beast.burst()
		level.sound("blast", heart(), 8.0)
		level.sound("splash", heart(), 6.0)
		level.town.walker.shake(1.0)
	elif beast:
		beast.fall(dir)
	else:
		folk.fall(dir)
	if dir.length() > 1.5 and global_position.y - level.town.floor_at(global_position.x, global_position.z) < 4.0:                # sent flying by those fists: up, over and down again, as far as the next wall
		var way := Vector3(dir.x, 0, dir.z).normalized()
		var far := 7.5
		while far > 1.0 and not level.sees(global_position + Vector3.UP, global_position + Vector3.UP + way * (far + 0.6)):
			far -= 1.3
		var from := global_position
		var to := from + way * far
		to.y = level.town.floor_at(to.x, to.z)
		var fly := create_tween().set_parallel()
		fly.tween_method(func(q: float) -> void: global_position = from.lerp(to, q) + Vector3.UP * sin(PI * q) * 2.6, 0.0, 1.0, 0.75)
		fly.tween_property(folk, "rotation", folk.rotation + Vector3(way.z, 0, -way.x) * TAU * 0.0 + Vector3(0, TAU * 1.25, 0), 0.75)
	level.sound("groan" if kind == "utopek" else "hurt", heart())
	var t := create_tween()
	t.tween_interval(9.0)
	t.tween_property(folk, "position:y", -0.8, 2.5)
	t.tween_callback(queue_free)


func act(how: String) -> void:
	if how == "glint":
		_glint()
		folk.low = true                                      # down on one knee behind the parapet, the rifle up
		folk.ready_up(4.0)
		return
	if how == "smoke":                                     # the bies goes, or comes
		level.puff(heart(), Color(0.16, 0.08, 0.14), 46)
		level.puff(heart(), Color(1.0, 0.36, 0.08), 16)
		level.sound("hex", heart())
		return
	if beast:
		if how == "fire":
			beast.breathe(float(d["wind"]), 1.5)
			level.sound("roar", heart())
			get_tree().create_timer(float(d["wind"]), false).timeout.connect(func() -> void: level.sound("flame", heart()))
		elif how == "swell":
			beast.swell(1.0)
		elif how == "gaze":
			beast.glare(float(d["wind"]) + 0.5)
			level.sound("hiss", heart())
		else:
			beast.strike(float(d.get("wind", 0.4)) + 0.35)
			level.sound("growl", heart())
		return
	if how in ["cut", "stab", "claw"] and d.has("wind"):
		folk.strike(how, float(d["wind"]) + 0.3, float(d["wind"]))
		return
	if kind == "ram":
		var t := create_tween()
		t.tween_property(folk, "position:z", 1.4, 0.7).set_ease(Tween.EASE_OUT)
		t.tween_property(folk, "position:z", -0.5, 0.18)
		t.tween_property(folk, "position:z", 0.0, 0.5)
		return
	folk.strike(how, 0.9 if how == "bow" else 0.62)


func _process(dt: float) -> void:
	if down:
		return
	folk.pace = speed_now
	rotation.y = yaw
	if is_instance_valid(_pole):
		var eye := get_viewport().get_camera_3d()
		if eye:
			var to := eye.global_position - global_position
			_sail.global_rotation.y = lerp_angle(_sail.global_rotation.y, atan2(to.x, to.z) + 0.35 * sin(Time.get_ticks_msec() * 0.0007 + id), minf(1.0, dt * 1.6))
	if (folk._low > 0.5) != _knelt:
		_knelt = not _knelt
		_box.shape.height = 1.46 if _knelt else 1.85
		_box.position.y = _box.shape.height * 0.5
	if kind in FLYERS or kind in ["babajaga", "mothgone"]:
		var s2 := Time.get_ticks_msec() * 0.001 + float(absi(id) % 9)
		var up: float = maxf(0.0, global_position.y - level.town.floor_at(global_position.x, global_position.z))
		if beast:
			beast.lift = up
		else:                                                # a broom leans forward, a mortar bobs
			folk.pace = 0.0
			folk.rotation.x = lerpf(folk.rotation.x, -0.22 * clampf(speed_now / 6.0, 0.0, 1.0), minf(1.0, dt * 4.0))
			folk.position.y = (0.55 if kind == "babajaga" else 0.0) + 0.10 * sin(s2 * 2.2)
	if beast:
		beast.pace = speed_now
	if kind in BEASTS:                                     # bounding along, or cropping the grass
		var b: Node3D = folk.get_child(folk.get_child_count() - 1)
		var run := clampf(speed_now / 4.0, 0.0, 1.0)
		var s := Time.get_ticks_msec() * 0.001
		b.position.y = absf(sin(s * 8.0)) * 0.28 * run
		b.rotation.x = sin(s * 8.0) * 0.16 * run + (1.0 - run) * 0.05 * sin(s * 0.7 + id)
	if kind == "hero":                                     # he doesn't run at them, he glides, and comes down with the blow
		_lift = lerpf(_lift, 1.15 if speed_now > 3.0 and folk._swing <= 0.0 else 0.0, minf(1.0, dt * 5.0))
		folk.position.y = _lift
		folk.rotation.x = -0.30 * _lift
	if machine:                                            # wheels, tracks, legs, rotors (machines.gd)
		var round := wrapf(yaw - _yaw_was, -PI, PI) / maxf(dt, 0.001)
		_yaw_was = yaw
		Machines.move(machine, speed_now, clampf(round, -2.0, 2.0), dt)
	_voice -= dt
	if _voice < 0.0:
		_voice = randf_range(5.0, 14.0)
		if kind == "utopek":
			level.sound("groan", heart())
		elif kind in ["wolf", "bear", "bigfoot"]:
			level.sound("howl" if kind == "wolf" else "growl", heart())
		elif kind == "mothman":
			level.sound("flutter", heart())
		elif kind in ["witch", "babajaga", "skrzat"]:
			level.sound("cackle", heart())
		elif kind == "basilisk":
			level.sound("hiss", heart())
		elif kind == "smok":
			level.sound("roar", heart(), -3.0)
		elif kind in ["leszy", "bies"]:
			level.sound("growl" if kind == "leszy" else "cackle", heart())
		elif d["side"] == 1 and speed_now > 1.0 and not kind in QUIET:          # (today's soldiers keep quiet)
			level.sound("shout", heart())
	if folk.riding and speed_now > 3.0:
		_hoof -= dt
		if _hoof < 0.0:
			_hoof = 0.36
			level.sound("hoof", global_position)
	if puppet:
		seen += dt
		var was := global_position
		global_position = global_position.lerp(_net, minf(1.0, dt * 11.0)) if was.distance_to(_net) < 9.0 else _net
		speed_now = lerpf(speed_now, was.distance_to(global_position) / maxf(dt, 0.001), 0.25)


func heard(p: Vector3, y: float, h: float) -> void:
	seen = 0.0
	_net = p
	yaw = lerp_angle(yaw, y, 0.6)
	hp = h


# ------------------------------------------------------------------ the host: thinking
func think(dt: float) -> void:
	if down:
		return
	_cool -= dt
	_look_t -= dt
	slow = maxf(0.0, slow - dt)
	alert = maxf(0.0, alert - dt)
	if has_meta("aboard"):             # riding on somebody's wagon: the level moves them
		speed_now = 0.0
		return
	if _held > 0.0:
		_held -= dt
		return
	if has_meta("perch"):
		_perched(dt)
		return
	speed_now = lerpf(speed_now, 0.0, minf(1.0, dt * 9.0))
	if level.hush > 0.0 and kind in MACHINES and d["side"] == 1:          # nobody's telling it what to do
		_wind = 0.0
		return
	if level.view["party"] and level._seated != Vector3.INF and post != Vector3.INF and not kind in MACHINES:          # at the feast: to your own place, and look at the table
		if _flat(post) > 0.3:
			_go(post, float(d["speed"]) * (1.0 if _flat(post) > 5.0 else 0.45), dt)
			if _flat(post) < 1.0 and not level.paths.open(global_position):
				global_position = global_position.lerp(post, minf(1.0, dt * 2.0))
		elif kind != "pope":
			_turn(level._seated - global_position, dt, 3.0)
		return
	if _wind > 0.0:                    # the arm is up: a moment to step back or raise your shield
		_wind -= dt
		_turn(level.place_of(_wind_at) - global_position, dt, 6.0)
		if _wind <= 0.0:
			_land()
		return
	if has_meta("wall"):               # ours, up on the castle's wall: he doesn't move, and shoots at whoever he sees
		if _look_t <= 0.0:
			_look_t = randf_range(0.5, 0.9)
			target = 0
			var far_ := float(d["reach"])
			for k: int in level.fighters:
				var o: Node3D = level.fighters[k]
				if not o.down and int(o.d["side"]) == 1 and o.global_position.distance_to(global_position) < far_ and level.sees(heart() + Vector3.UP * 0.3, o.heart()):
					far_ = o.global_position.distance_to(global_position)
					target = k
		if target != 0 and level.place_of(target) != Vector3.INF:
			_turn(level.place_of(target) - global_position, dt, 6.0)
			if _cool <= 0.0:
				_begin(0.3)
		return
	if kind == "ram":
		_roll(dt)
		return
	if kind == "drone":
		_hover(dt)
		return
	if kind == "mothgone":
		var way := Vector3(post.x - global_position.x, 0, post.z - global_position.z)
		global_position += way.limit_length(float(d["speed"]) * dt) + Vector3.UP * 3.4 * dt
		speed_now = float(d["speed"])
		_turn(way, dt, 3.0)
		if way.length() < 6.0:
			level.drop(id)
		return
	if kind in FLYERS and not fleeing:
		_swoop(dt)
		return
	if _spit > 0.0:                    # the dragon, while the fire lasts: he swings his head after you, but slowly
		_spit -= dt
		if target != 0 and level.place_of(target) != Vector3.INF:
			_turn(level.place_of(target) - global_position, dt, 0.8)
		return
	if kind == "smok":
		var call_: Vector3 = level.lure(self)
		if call_ != Vector3.INF:
			if _flat(call_) > 5.2:
				_go(call_, float(d["speed"]) * 1.15, dt)
			else:
				_turn(call_ - global_position, dt, 3.0)
			return
	if kind == "bies":
		_blink_t -= dt
		if _blink_t <= 0.0 and target != 0 and _wind <= 0.0:
			_blink_t = randf_range(3.0, 4.8)
			_vanish()
			return
	if fleeing:
		_go(post, float(d["speed"]) * 1.35, dt)
		return
	if d["how"] == "":
		if post != Vector3.INF and _flat(post) > 1.3:
			_go(post, d["speed"], dt)
		return
	if _look_t <= 0.0:
		_look_t = randf_range(0.45, 0.75)
		target = level.choose(self)
	var to: Vector3 = level.place_of(target) if target != 0 else Vector3.INF
	if to == Vector3.INF:
		if task != Vector3.INF and d["side"] == 0:
			_soldier(to, dt)
		elif post != Vector3.INF and _flat(post) > 1.5:
			_go(post, d["speed"], dt)
		return
	if task != Vector3.INF and d["side"] == 0 and _soldier(to, dt):
		return
	if task == Vector3.INF and d["side"] == 0 and post != Vector3.INF and global_position.distance_to(post) > 22.0 and _flat(to) > 5.0:
		_go(post, d["speed"], dt)          # guards don't wander off
		return
	if d["side"] == 0 and d["how"] != "bow" and level.gate_between(to, global_position):
		if post != Vector3.INF and _flat(post) > 1.5:
			_go(post, d["speed"], dt)
		return
	var gun: bool = d["how"] in ["gun", "mg"]
	if d["side"] == 1 and level.gate_between(global_position, to) and not (gun and _flat(to) < float(d["reach"]) * 0.8 and level.sees(heart(), to + Vector3.UP * 1.5)):
		_at_gate(dt)
		return
	if kind in HORSEMEN and _charge(to, dt):
		return
	var far := _flat(to)
	var reach: float = d["reach"]
	var shoots: bool = d["how"] in ["bow", "gun", "mg"]
	if shoots and to.y - global_position.y > 8.0:             # (they try it from farther off when you're up a tower)
		reach *= 1.3
	if far > 9.0:
		_backed = maxf(0.0, _backed - dt)
	if d["side"] == 1 and target > 0 and to.y - global_position.y > 8.0 and far < 60.0 and not has_meta("hold"):          # you're up a tower: out from under it, to where they can see you
		if not shoots:                                       # (a sabre's no use: they wait, out of your sight if they can)
			_stand_t -= dt
			if _stand_t <= 0.0:
				_stand_t = 5.0
				_stand = _corner(to)
			if _stand != Vector3.INF and _flat(_stand) > 0.8:
				_go(_stand, d["speed"], dt)
			return
		if not level.sees(heart(), to + Vector3.UP * 1.2):
			_stand_t -= dt
			if _stand_t <= 0.0:
				_stand_t = randf_range(4.0, 7.0)
				_stand = level.vantage(level.town.high.rail(to) if level.town.high else to, global_position, minf(float(d["reach"]) * 1.2, 70.0))
				if _stand == Vector3.INF:
					_stand = _corner(to)
			if _stand != Vector3.INF and _flat(_stand) > 1.0:
				_go(_stand, d["speed"], dt)
			else:                                            # (there: waiting for you to show yourself)
				_turn(to - global_position, dt, 4.0)
			return
		else:
			_stand_t = 0.0
	if d["side"] == 1 and _clever(to, far, shoots, dt):
		return
	if d["side"] == 1 and alert > 0.0 and not hunt and post != Vector3.INF and absi(id) % 3 == 0 and _stay_by(to, far, shoots, dt):          # one in three stays with what they're guarding
		return
	if shoots and (_backed < 2.5 or kind in WHEELS) and far < (6.0 if not kind in WHEELS else (0.0 if kind == "hydrant" else 22.0)) and d["side"] == 1 and level.paths.open(global_position + (global_position - to).normalized() * 1.5):
		_go(global_position + (global_position - to).normalized() * 4.0, d["speed"], dt)          # archers back off, a few steps; then they stand and fight (one ran the whole length of the town in front of an axe)
		_backed += dt
		_turn(to - global_position, dt, 6.0)
		return
	if shoots:
		if far < reach and _cool <= 0.35 and level.sees(heart(), to + Vector3.UP * 1.2):
			_turn(to - global_position, dt, 7.0)
			if _cool <= 0.0:
				_begin(0.75 if d["how"] == "bow" else 0.3)
		elif has_meta("hold") and post != Vector3.INF:          # told to hold a place (a hilltop): they don't come down for anybody
			if _flat(post) > 1.5:
				_go(post, d["speed"], dt)
			else:
				_turn(to - global_position, dt, 4.0)
		elif far > reach * 0.55 or not level.sees(heart(), to + Vector3.UP * 1.2):
			if post == Vector3.INF or d["side"] == 1:
				_go(to, d["speed"], dt)
		else:
			_turn(to - global_position, dt, 4.0)
		return
	var waiting: bool = d["side"] == 1 and level.crowded(target, self)          # no more than three at you at once: the rest circle
	if far < reach * 0.92 and absf(to.y - global_position.y) < 2.2 and not waiting:
		_turn(to - global_position, dt, 8.0)
		if _cool <= 0.0:
			_begin(float(d.get("wind", 0.45)))
		elif kind == "basilisk":                         # it likes to look from a few steps off
			_move(((global_position - to).normalized() * clampf(7.5 - far, -1.0, 1.0) * float(d["speed"]) * (0.4 if slow > 0.0 else 0.8) + (global_position - to).normalized().cross(Vector3.UP) * _side * 0.7) * dt)
			speed_now = 1.6
		elif _cool > 0.3 and kind != "utopek":          # step round you between blows
			var round_ := (global_position - to).normalized().cross(Vector3.UP) * _side
			_move(round_ * 1.1 * dt)
			if randf() < dt * 0.5:
				_side = -_side
		return
	if waiting and far < 4.5:
		var round_ := (global_position - to).normalized().cross(Vector3.UP) * _side
		_move((round_ * 1.3 + (global_position - to).normalized() * (3.4 - far) * 0.8) * dt)
		speed_now = 1.3
		_turn(to - global_position, dt, 6.0)
		return
	_go(to, d["speed"], dt)


## Shot at from further than he can shoot back: behind the nearest corner, and wait for them there
func _stay_by(to: Vector3, far: float, shoots: bool, dt: float) -> bool:
	if far < (float(d["reach"]) if shoots else 14.0):
		return false
	_stand_t -= dt
	if _stand_t <= 0.0:
		_stand_t = randf_range(5.0, 8.0)
		_stand = _corner(to)
	if _stand != Vector3.INF and _flat(_stand) > 0.8 and _stand.distance_to(post) < 16.0:
		_go(_stand, float(d["speed"]) * 1.2, dt)
	else:
		_turn(to - global_position, dt, 5.0)
	return true


func squad_no(_q: Dictionary) -> int:
	return absi(id) / 5 % 3


## One of yours, in a squad: on the way to where it's needed he stops to shoot whenever he can; there, he fires, gets behind the corner for a moment, and fires again. false: do as anybody does (blades, close to)
func _soldier(to: Vector3, dt: float) -> bool:
	var shoots: bool = d["how"] in ["bow", "gun", "mg"]
	var home := _flat(task)
	if to != Vector3.INF:
		var far := _flat(to)
		if not shoots:
			if busy or far < 12.0:
				return false
		else:
			if home < 3.0 and _clever(to, far, true, dt):
				return true
			if far < float(d["reach"]) and level.sees(heart(), to + Vector3.UP * 1.2):
				if _cool <= 0.3:
					_turn(to - global_position, dt, 9.0)
					if _cool <= 0.0:
						_begin(0.75 if d["how"] == "bow" else 0.3)
					return true
				if home > 1.6:
					_go(task, float(d["speed"]) * 1.1, dt)
				else:
					_turn(to - global_position, dt, 6.0)
				return true
	if home > 1.6:
		_go(task, float(d["speed"]) * (1.25 if home > 14.0 else (1.1 if busy else 0.85)), dt)
	else:
		var see := to if to != Vector3.INF else task_look
		if see != Vector3.INF:
			_turn(see - global_position, dt, 3.0)
	return true


## A big flag on a pole, so that you see from far away whose they are
static var _cloths := {}
func carry_flag(what: String) -> void:
	banner = what
	if is_instance_valid(_pole):
		_pole.queue_free()
		_pole = null
		_sail = null
	if what == "":
		return
	_pole = Node3D.new()
	var up := 1.05 if folk.riding else 0.0
	_pole.position = Vector3(-0.24, 0.75 + up, 0.24)
	_pole.rotation = Vector3(0.10, 0, 0.05)
	var p := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.018
	c.bottom_radius = 0.024
	c.height = 3.9
	c.radial_segments = 8
	c.material = level.town._paintbox(Color(0.42, 0.31, 0.19))
	p.mesh = c
	p.position.y = 1.95
	_pole.add_child(p)
	var tip := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.05
	s.height = 0.14
	s.radial_segments = 8
	s.rings = 4
	s.material = level.town._paintbox(Color(0.72, 0.56, 0.20), 0.4, 0.7)
	tip.mesh = s
	tip.position.y = 3.95
	_pole.add_child(tip)
	if not _cloths.has(what):
		var q := PlaneMesh.new()
		q.size = Vector2(2.7, 1.65)
		q.subdivide_width = 14
		q.subdivide_depth = 3
		q.orientation = PlaneMesh.FACE_Z
		var m := ShaderMaterial.new()
		m.shader = preload("res://scripts/data/made.gd").shader("bigflag")
		m.set_shader_parameter("cloth", preload("res://scripts/marks.gd").cloth(what))
		q.material = m
		_cloths[what] = q
	var f := MeshInstance3D.new()
	f.mesh = _cloths[what]
	f.position = Vector3(-1.36, 0, 0)                    # (its own +x is at the pole: the shader's UV.x = 1)
	f.visibility_range_end = 380.0
	_sail = Node3D.new()
	_sail.position.y = 3.02
	_sail.rotation.y = PI * 0.5
	_sail.add_child(f)
	_pole.add_child(_sail)
	add_child(_pole)


## They don't all come straight at you (asked): two in five go round to your left or your right, and whoever shoots gets behind a corner after a few shots, or when hit
func _clever(to: Vector3, far: float, shoots: bool, dt: float) -> bool:
	if kind in MACHINES or kind in HORSEMEN or kind in WILD or folk.riding or has_meta("hold") or has_meta("calm"):
		return false
	_cover_t -= dt
	if _cover != Vector3.INF:
		if _cover_t <= 0.0 or far < 7.0:
			_cover = Vector3.INF
			_cover_t = 0.0
		elif _flat(_cover) > 0.8:
			_go(_cover, float(d["speed"]) * 1.15, dt)
			return true
		else:
			_turn(to - global_position, dt, 5.0)
			return true
	elif shoots and _fired >= 2 + absi(id) % 3 and far > 9.0 and _cover_t < -2.0:
		_fired = 0
		_cover_t = 0.0
		_cover = _corner(to)
		if _cover != Vector3.INF:
			_cover_t = randf_range(2.2, 3.6)
			return true
	if not hunt or d["side"] == 0:                          # (yours go round in whole squads: squads.gd)
		return false
	if _round_for != target:
		_round_for = target
		_round = Vector3.INF
		_round_t = 13.0
	var way := {2: 1.0, 3: -1.0}.get(absi(id) % 5, 0.0) as float
	if way == 0.0 or _round_t <= 0.0 or far > 55.0:
		return false
	if _round == Vector3.INF:
		if far < 15.0:
			return false
		var out := Vector3(global_position.x - to.x, 0, global_position.z - to.z).normalized().rotated(Vector3.UP, 1.25 * way)
		var p := to + out * clampf(far * 0.6, 12.0, 24.0)
		var c: Vector3 = level.paths.place(level.paths.nearest(p))
		if Vector2(c.x - p.x, c.z - p.z).length() > 6.0 or not level.paths.joined(global_position, c) or level.gate_between(global_position, c) or level.wet(global_position, c):
			_round_t = 0.0
			return false
		_round = c
	_round_t -= dt
	if _flat(_round) < 3.0 or far < 7.0:
		_round_t = 0.0
		return false
	_go(_round, float(d["speed"]) * 1.1, dt)
	return true


## The nearest place a few steps off where you can't see them
func _corner(to: Vector3) -> Vector3:
	for r: float in [3.5, 6.5]:
		var best := Vector3.INF
		var near := 1e9
		for i in 8:
			var p := global_position + Vector3(r, 0, 0).rotated(Vector3.UP, TAU * i / 8.0 + id)
			var off := Vector2(p.x - to.x, p.z - to.z).length()
			if off < 8.0 or off > near or not level.paths.open(p) or not level.paths.clear(global_position, p):
				continue
			p.y = level.town.floor_at(p.x, p.z)
			if not level.sees(p + Vector3.UP * 1.2, to + Vector3.UP * 1.45):
				best = p
				near = off
		if best != Vector3.INF:
			return best
	return Vector3.INF


## The ram only moves while somebody's pushing it
func _roll(dt: float) -> void:
	var hands := 0
	for o: int in level.fighters:
		var f: Node3D = level.fighters[o]
		hands += int(f.kind in ["raider", "heavy"] and not f.down and _flat(f.global_position) < 9.0)
	if hands == 0 or level.town.era.gate_shut < 0.5:
		return
	if _flat(level.RAM_SPOT) > 0.8:
		_go(level.RAM_SPOT, float(d["speed"]) * minf(1.6, 0.7 + 0.2 * hands), dt)
	else:
		_turn(level.GATE_FACE, dt)
		if _cool <= 0.0:
			_cool = d["every"]
			level.acted(id, "ram")
			level.hit_gate(float(d["dmg"]))


## A drone: straight there through the air, keeps some way off and above, shoots when it can see you
func _hover(dt: float) -> void:
	if _look_t <= 0.0:
		_look_t = randf_range(0.5, 0.9)
		target = level.choose(self)
	var to: Vector3 = level.place_of(target) if target != 0 else Vector3.INF
	var aim := post if to == Vector3.INF else to + (global_position - to).normalized() * 16.0
	if aim == Vector3.INF:
		return
	var flat := Vector3(aim.x - global_position.x, 0, aim.z - global_position.z)
	var v := flat.limit_length(float(d["speed"]) * dt)
	var p := global_position + v
	var floor_: float = level.town.floor_at(p.x, p.z)
	p.y = lerpf(global_position.y, maxf(floor_ + FLIES, level.town.height(p.x, p.z) + FLIES), minf(1.0, dt * 2.0))
	global_position = p
	speed_now = v.length() / maxf(dt, 0.001)
	if to != Vector3.INF:
		_turn(to - global_position, dt, 5.0)
		if _flat(to) < float(d["reach"]) and _cool <= 0.0 and level.sees(heart(), to + Vector3.UP * 1.2):
			_begin(0.2)


## Something that flies: round you up in the air, throwing things (a witch), or down at you with its claws and up again (the moth man). A lamp somebody has lit calls the moth man (level.lure()).
func _swoop(dt: float) -> void:
	if _look_t <= 0.0:
		_look_t = randf_range(0.5, 0.9)
		target = level.choose(self)
		if randf() < 0.12:
			_air_side = -_air_side
	var to: Vector3 = level.place_of(target) if target != 0 else Vector3.INF
	var call_: Vector3 = level.lure(self) if level.has_method("lure") else Vector3.INF
	var high := 7.5 if kind == "witch" else 9.0
	var aim := post
	if call_ != Vector3.INF:                                 # round and round the light, low, as moths do
		var a := Time.get_ticks_msec() * 0.0011 * _air_side
		aim = call_ + Vector3(cos(a), 0, sin(a)) * 4.5
		high = 4.2
		_dive = 0.0
	elif to != Vector3.INF:
		var r := 15.0 if kind == "witch" else 13.0
		var from := Vector3(global_position.x - to.x, 0, global_position.z - to.z)
		aim = to + (from.normalized() if from.length() > 0.5 else Vector3.RIGHT).rotated(Vector3.UP, 0.55 * _air_side) * r
		if _dive > 0.0:
			_dive -= dt
			aim = to
			high = 0.35
			if _flat(to) < float(d["reach"]) and global_position.y - to.y < 2.2:
				if _cool <= 0.0:
					_begin(float(d["wind"]))
				_dive = minf(_dive, 0.35)
		elif kind == "mothman" and _cool <= 0.0 and level.sees(heart(), to + Vector3.UP * 1.2):
			_dive = 2.6
			level.sound("flutter", heart())
	if aim == Vector3.INF:
		return
	var flat := Vector3(aim.x - global_position.x, 0, aim.z - global_position.z)
	var v := flat.limit_length(float(d["speed"]) * (1.35 if _dive > 0.0 else 0.75) * dt)
	var p := global_position + v
	var floor_: float = maxf(level.town.floor_at(p.x, p.z), level.town.height(p.x, p.z))
	p.y = lerpf(global_position.y, floor_ + high, minf(1.0, dt * (3.2 if _dive > 0.0 else 1.6)))
	if not level.sees(global_position + Vector3.UP * 0.8, p + v.normalized() * 1.2 + Vector3.UP * 0.8):          # (a tree or a house in the way: over it)
		p = global_position + Vector3.UP * 5.0 * dt
	global_position = p
	_fly = p.y - floor_
	speed_now = v.length() / maxf(dt, 0.001)
	_turn((to if to != Vector3.INF and call_ == Vector3.INF else aim) - global_position, dt, 5.0)
	if kind == "witch" and to != Vector3.INF and _flat(to) < float(d["reach"]) and _cool <= 0.0 and level.sees(heart(), to + Vector3.UP * 1.2):
		_begin(0.35)


func _begin(secs: float) -> void:
	_wind = secs
	_wind_at = target
	_cool = float(d["every"]) * randf_range(0.9, 1.25)
	level.acted(id, d["how"])


func _land() -> void:
	var to: Vector3 = level.place_of(_wind_at)
	if to == Vector3.INF:
		return
	_fired += 1
	if d["how"] == "gaze":
		if _flat(to) < 2.8:
			level.blow(self, _wind_at, 18.0)
		elif _flat(to) < float(d["reach"]) + 1.0 and level.sees(heart() + Vector3.UP * 0.8, to + Vector3.UP * 1.4):
			level.gaze(self, _wind_at, float(d["dmg"]))
		return
	if d["how"] == "fire":
		_flames()
		return
	if d["how"] == "bow":
		level.arrow(self, _wind_at)
	elif d["how"] in ["gun", "mg"]:
		_burst(_wind_at, 1 if d["how"] == "gun" else 5)
	elif _flat(to) < float(d["reach"]) + 0.35 and absf(to.y - global_position.y) < 2.4:
		level.blow(self, _wind_at, float(d["dmg"]))


## Six breaths of fire, in a narrow cone before him: whoever's in it and in sight
func _flames() -> void:
	_spit = 1.5
	for i in 6:
		if down or not is_inside_tree():
			return
		var ahead := Vector3(-sin(yaw), 0, -cos(yaw))
		var from := global_position + Vector3.UP * 2.2 + ahead * 2.6
		for k: int in level.standing():
			var p: Vector3 = level.place_of(k)
			var to := Vector3(p.x - global_position.x, 0, p.z - global_position.z)
			if to.length() < 15.0 and (to.length() < 3.2 or absf(ahead.signed_angle_to(to, Vector3.UP)) < 0.36) and level.sees(from, p + Vector3.UP * 1.2):
				level.blow(self, k, float(d["dmg"]))
		await get_tree().create_timer(0.24, false, true).timeout


## The bies: a puff of smoke here, and he's behind you
func _vanish() -> void:
	var to: Vector3 = level.place_of(target)
	if to == Vector3.INF:
		return
	for i in 10:
		var p := to + Vector3(randf_range(6.0, 12.0), 0, 0).rotated(Vector3.UP, randf() * TAU)
		var c: Vector3 = level.paths.place(level.paths.nearest(p))
		if Vector2(c.x - p.x, c.z - p.z).length() < 3.0 and level.paths.joined(c, global_position) and level.sees(c + Vector3.UP * 1.4, to + Vector3.UP * 1.3):
			level.acted(id, "smoke")
			global_position = c
			_path = PackedVector3Array()
			_turn(to - c, 1.0, 9.0)
			_cool = maxf(_cool, 0.7)
			get_tree().create_timer(0.14, false, true).timeout.connect(func() -> void:
				if is_inside_tree() and not down:
					level.acted(id, "smoke"))
			return


func _burst(key: int, n: int) -> void:
	for i in n:
		if down or not is_inside_tree():
			return
		level.shot(self, key)
		if i < n - 1:
			await get_tree().create_timer(0.1, false, true).timeout


## Knocked back a little by a blow, and put off their stroke
func stagger(dir: Vector3, k: float) -> void:
	if has_meta("perch") or has_meta("wall"):              # (up on his roof: it puts him off his aim, but he stays up there)
		_aim = 0.0
		_cool = maxf(_cool, 2.0)
		return
	if kind in MACHINES or kind in ["heavy", "chief", "hero", "leader", "pmuk", "pmjp", "ataman", "pasha", "bigfoot", "basilisk", "babajaga", "mothman", "leszy", "smok"] or folk.riding:
		return
	var away := Vector3(dir.x, 0, dir.z).normalized()
	_move(away * 0.55 * k)
	_fired += 2                        # (hit: time to get behind something)
	_held = 0.18 * k
	_wind = 0.0
	_cool = maxf(_cool, 0.45)


func _flat(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()


func _turn(dir: Vector3, dt: float, quick := 7.0) -> void:
	if Vector2(dir.x, dir.z).length() > 0.05:
		yaw = lerp_angle(yaw, atan2(-dir.x, -dir.z), minf(1.0, dt * quick))


## A horseman rides through you, turns, and comes again
func _charge(to: Vector3, dt: float) -> bool:
	if _over != Vector3.INF:
		if _flat(to) < float(d["reach"]) and _cool <= 0.0:
			_cool = d["every"]
			level.acted(id, "stab")
			level.blow(self, target, float(d["dmg"]))
		if _flat(_over) < 2.5 or _go(_over, d["speed"], dt) == false:
			_over = Vector3.INF
			_cool = maxf(_cool, 0.4)
		return true
	if _flat(to) < 30.0 and level.paths.clear(global_position, to):
		var dir := (to - global_position)
		dir.y = 0.0
		dir = dir.normalized()
		for l: float in [15.0, 10.0, 6.0, 3.0]:
			var p := to + dir.rotated(Vector3.UP, randf_range(-0.5, 0.5)) * l
			if level.paths.open(p) and level.paths.clear(to, p):
				_over = Vector3(p.x, 0, p.z)
				return true
	return false


func _at_gate(dt: float) -> void:
	var far_: bool = d["how"] in ["bow", "gun", "mg"]
	var side_ := Vector3(-level.GATE_FACE.z, 0, level.GATE_FACE.x)
	var g: Vector3 = level.GATE_SPOT - level.GATE_FACE * (12.0 if far_ else 0.0) + side_ * float(absi(id) % 5 - 2) * (1.0 if not far_ else 2.6)
	if _flat(g) > 1.1:
		_go(g, d["speed"], dt)
		return
	_turn(level.GATE_FACE, dt)
	if _cool <= 0.0:
		_cool = float(d["every"]) * 1.2
		if far_:                                    # they shoot at whoever is up on the wall
			target = level.on_the_wall()
			if target != 0 and level.gate_guns and not level.sees(heart(), level.place_of(target) + Vector3.UP * 1.4):
				target = 0
			if target != 0:
				_begin(0.75)
			elif kind in WHEELS or kind == "robot":     # or into the barricade
				level.acted(id, "mg")
				level.hit_gate(float(d["dmg"]) * 5.0)
			elif level.gate_guns:                      # (2032: with nobody to shoot at, they shoot that to bits too)
				level.acted(id, "gun")
				level.hit_gate(float(d["dmg"]) * 0.2)
			return
		level.acted(id, d["how"])
		level.hit_gate(float(d["dmg"]) * 0.35)


## One step on the way there. False: can't get any nearer
func _go(to: Vector3, speed: float, dt: float) -> bool:
	_path_t -= dt
	if (_path_t <= 0.0 or _path_to.distance_to(to) > 5.0) and level.may_path():
		_path_t = 0.7 + minf(_flat(to), 75.0) * 0.04 + randf() * 0.5
		_path_to = to
		if _flat(to) < 26.0 and level.paths.clear(global_position, to):
			_path = PackedVector3Array([to])
		else:
			_path = level.paths.find(global_position, to)
			if _path.size() == 0:
				_path_t += 2.0
		_i = 0
	var aim := to
	if _i + 1 >= _path.size() and _flat(to) > 12.0 and _path.size() > 1 and _flat(_path[-1]) < 6.0:
		_path_t = 0.0                    # at the next corner: on to the one after
	while _i < _path.size():
		if _i + 1 < _path.size() and (_flat(_path[_i]) < 1.1 or (_i + 3 < _path.size() and _flat(_path[_i + 3]) < 9.0 and level.paths.clear(global_position, _path[_i + 3]))):
			_i += 1
			continue
		aim = _path[_i]
		break
	var dir := Vector3(aim.x - global_position.x, 0, aim.z - global_position.z)
	if dir.length() < 0.25:
		return _path.size() > 0 and _i < _path.size() - 1
	dir = dir.normalized() + level.apart(self)
	if dir.length() > 1.0:
		dir = dir.normalized()
	if slow > 0.0:
		speed *= 0.42
	_move(dir * speed * dt)
	speed_now = speed * dir.length()
	_turn(dir, dt, 6.0 if not folk.riding else 3.6)
	_stuck += dt
	if _stuck > 1.6:
		if _last.distance_to(global_position) < 0.5:
			_path_t = 0.0
			_over = Vector3.INF
			var c: Vector2i = level.paths.nearest(global_position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)))
			_move((level.paths.place(c) - global_position).limit_length(0.7), true)
		_last = global_position
		_stuck = 0.0
	return true


func _move(v: Vector3, force := false) -> void:
	var p := global_position + Vector3(v.x, 0, v.z)
	if not force and not level.paths.open(p) and level.paths.open(global_position):           # slide along whatever it is
		if level.paths.open(global_position + Vector3(v.x, 0, 0)):
			p = global_position + Vector3(v.x, 0, 0)
		elif level.paths.open(global_position + Vector3(0, 0, v.z)):
			p = global_position + Vector3(0, 0, v.z)
		else:
			return
	p.y = level.town.floor_at(p.x, p.z)
	if kind == "utopek":
		p.y = maxf(p.y, level.town.river - 1.1)
	global_position = p
