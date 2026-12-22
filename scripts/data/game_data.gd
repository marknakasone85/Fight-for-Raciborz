extends RefCounted
## Numbers the whole game shares.

const GAME_VERSION := "0.9.0"
const NET_VERSION := "r11"          # change it when the messages between computers change
const MAX_PLAYERS := 4
## how hard their blows land, and how many of them come
const DIFFICULTY := {"easy": {"hurt": 0.6, "many": 0.8}, "normal": {"hurt": 0.85, "many": 1.0}, "hard": {"hurt": 1.15, "many": 1.25}}
