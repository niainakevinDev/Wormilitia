class_name Defs
extends RefCounted
## Données statiques : armes, skins, cartes.

const GRAVITY := 900.0
const TS := 3                 # unités monde par pixel de terrain
const MAP_W := 1024
const MAP_H := 512
const WORLD_W := 3072
const WORLD_H := 1536

const MAPS := ["Collines", "Montagne de glace", "Cavernes", "Désert", "Base militaire", "Lune", "Temple de la jungle", "Forteresse", "Volcan"]
const FRAGS := [10, 15, 25, 50]
const TIMES := [3, 5, 10, 0]
const BOT_NAMES := ["Rampy", "Gluant", "Tortillard", "Lombric", "Vermine", "Sillon", "Asticot", "Anguille"]

const SKINS := [
	{"n": "Opérateur", "body": "#4a5a3a", "acc": "#2f3a24", "skin": "#e0b890", "hat": "tactical"},
	{"n": "Commando", "body": "#2b2b33", "acc": "#a02a22", "skin": "#e8b98a", "hat": "skull"},
	{"n": "Spectre", "body": "#1c1c26", "acc": "#c0392b", "skin": "#d8c0a8", "hat": "hood"},
	{"n": "Spartan", "body": "#3a3f48", "acc": "#c8761e", "skin": "#e0b890", "hat": "visor"},
	{"n": "Mercenaire", "body": "#3a3a3a", "acc": "#7a1f1f", "skin": "#e8b98a", "hat": "skull"},
	{"n": "Gaz", "body": "#3a4a30", "acc": "#a88a28", "skin": "#d8b890", "hat": "gasmask"},
	{"n": "Cyborg", "body": "#2c3138", "acc": "#3dd6ff", "skin": "#b8c4d0", "hat": "visor"},
	{"n": "Ninja", "body": "#1c1c24", "acc": "#3a3a48", "skin": "#e8b98a", "hat": "ninja"},
	{"n": "Légionnaire", "body": "#6a5a3a", "acc": "#4a3c26", "skin": "#d8a878", "hat": "helmet"},
	{"n": "Démolisseur", "body": "#4a4038", "acc": "#6a5a48", "skin": "#e0b890", "hat": "heavy"},
	{"n": "Arctique", "body": "#aab4be", "acc": "#6a7a8a", "skin": "#e8c8a8", "hat": "tactical"},
	{"n": "Désert", "body": "#8a7248", "acc": "#5a4a2c", "skin": "#d8a878", "hat": "bandana"},
	{"n": "Jungle", "body": "#3a5030", "acc": "#243a1c", "skin": "#c89868", "hat": "bandana"},
	{"n": "Urbain", "body": "#3c4048", "acc": "#22252b", "skin": "#e0b890", "hat": "cap"},
	{"n": "Infecté", "body": "#3a4a34", "acc": "#6a1818", "skin": "#8aa878", "hat": "none"},
	{"n": "Pilote", "body": "#4a5560", "acc": "#c8761e", "skin": "#e0b890", "hat": "heavy"},
	{"n": "Élite", "body": "#16161a", "acc": "#c8a040", "skin": "#e8c8a8", "hat": "visor"},
	{"n": "Titan", "body": "#6a5a28", "acc": "#22201a", "skin": "#e8b98a", "hat": "visor"},
	{"n": "Rebelle", "body": "#5a2a22", "acc": "#2a1612", "skin": "#c89868", "hat": "bandana"},
	{"n": "Tireur d'élite", "body": "#4a5230", "acc": "#2e3420", "skin": "#d8b890", "hat": "hood"},
]

# n=nom t=type dmg cd=cadence mag=chargeur ammo=total rl=rechargement spd spr=dispersion(deg) pel=plombs/roquettes
# rad=rayon explosion fuse life grav bnc kb auto inf=infini home impact prox kids kid kspread kmin kmax
const W := {
	"pistol": {"n": "Pistolet", "t": "bullet", "dmg": 14, "cd": 0.28, "mag": 12, "ammo": 12, "rl": 1.0, "spd": 1500, "spr": 1.5, "col": "#d8d8d8", "len": 17, "th": 4, "inf": true, "life": 0.8, "kb": 40},
	"magnum": {"n": "Magnum .44", "t": "bullet", "dmg": 42, "cd": 0.55, "mag": 6, "ammo": 66, "rl": 1.8, "spd": 1900, "spr": 0.8, "col": "#c8c8d0", "len": 24, "th": 5, "life": 1.0, "kb": 260},
	"uzi": {"n": "Uzi", "t": "bullet", "dmg": 8, "cd": 0.07, "mag": 32, "ammo": 288, "rl": 1.4, "spd": 1400, "spr": 5, "col": "#ffd24a", "len": 21, "th": 5, "auto": true, "life": 0.7, "kb": 30},
	"mp5": {"n": "MP5", "t": "bullet", "dmg": 9, "cd": 0.075, "mag": 30, "ammo": 300, "rl": 1.5, "spd": 1500, "spr": 3.5, "col": "#9aa2af", "len": 26, "th": 5, "auto": true, "life": 0.8, "kb": 35},
	"ak": {"n": "AK-47", "t": "bullet", "dmg": 12, "cd": 0.11, "mag": 30, "ammo": 300, "rl": 1.7, "spd": 1700, "spr": 2.5, "col": "#e0a050", "len": 34, "th": 5, "auto": true, "life": 0.9, "kb": 60},
	"m4": {"n": "Carabine M4", "t": "bullet", "dmg": 13, "cd": 0.095, "mag": 30, "ammo": 270, "rl": 1.6, "spd": 1800, "spr": 2.0, "col": "#6a707c", "len": 34, "th": 5, "auto": true, "life": 1.0, "kb": 60},
	"lmg": {"n": "Mitrailleuse lourde", "t": "bullet", "dmg": 14, "cd": 0.085, "mag": 100, "ammo": 400, "rl": 4.0, "spd": 1700, "spr": 4, "col": "#4a505a", "len": 38, "th": 6, "auto": true, "life": 1.0, "kb": 70},
	"minigun": {"n": "Minigun", "t": "bullet", "dmg": 7, "cd": 0.045, "mag": 100, "ammo": 600, "rl": 3.0, "spd": 1500, "spr": 6, "col": "#8a8f99", "len": 36, "th": 9, "auto": true, "life": 0.8, "kb": 25},
	"shotgun": {"n": "Fusil à pompe", "t": "bullet", "dmg": 9, "cd": 0.75, "mag": 6, "ammo": 60, "rl": 2.0, "spd": 1300, "spr": 9, "pel": 8, "col": "#b07040", "len": 34, "th": 6, "life": 0.35, "kb": 90},
	"spas": {"n": "SPAS-12", "t": "bullet", "dmg": 8, "cd": 0.38, "mag": 8, "ammo": 64, "rl": 2.2, "spd": 1300, "spr": 8, "pel": 8, "col": "#3a404a", "len": 33, "th": 6, "life": 0.34, "kb": 80},
	"doublebarrel": {"n": "Double canon", "t": "bullet", "dmg": 11, "cd": 0.9, "mag": 2, "ammo": 40, "rl": 1.6, "spd": 1250, "spr": 10, "pel": 14, "col": "#8a6a3a", "len": 32, "th": 6, "life": 0.32, "kb": 110},
	"dmr": {"n": "Fusil de précision", "t": "bullet", "dmg": 38, "cd": 0.35, "mag": 10, "ammo": 90, "rl": 2.0, "spd": 2600, "spr": 0.3, "col": "#6a707c", "len": 38, "th": 5, "life": 1.1, "kb": 160},
	"sniper": {"n": "Sniper", "t": "bullet", "dmg": 75, "cd": 1.3, "mag": 5, "ammo": 55, "rl": 2.3, "spd": 3200, "spr": 0.1, "col": "#6fa8dc", "len": 40, "th": 4, "life": 1.2, "kb": 300},
	"crossbow": {"n": "Arbalète", "t": "bullet", "dmg": 55, "cd": 0.9, "mag": 4, "ammo": 44, "rl": 1.6, "spd": 1300, "spr": 0.5, "grav": 0.35, "col": "#a0703a", "len": 28, "th": 5, "life": 2.0, "kb": 200},
	"shuriken": {"n": "Shurikens", "t": "bullet", "dmg": 22, "cd": 0.16, "mag": 12, "ammo": 120, "rl": 1.4, "spd": 1100, "spr": 2, "grav": 0.25, "col": "#c8d0dc", "len": 16, "th": 4, "auto": true, "life": 1.4, "kb": 60},
	"bazooka": {"n": "Bazooka", "t": "rocket", "dmg": 75, "cd": 1.0, "mag": 1, "ammo": 20, "rl": 1.6, "spd": 760, "grav": 0.08, "rad": 75, "col": "#5b7f3a", "len": 34, "th": 10, "life": 6.0},
	"rpg": {"n": "RPG-7", "t": "rocket", "dmg": 85, "cd": 1.1, "mag": 1, "ammo": 16, "rl": 1.8, "spd": 1000, "grav": 0.05, "rad": 80, "col": "#7a8a4a", "len": 36, "th": 9, "life": 4.0},
	"homing": {"n": "Missile guidé", "t": "rocket", "dmg": 55, "cd": 1.2, "mag": 1, "ammo": 12, "rl": 2.0, "spd": 470, "home": true, "rad": 58, "col": "#c04a4a", "len": 32, "th": 9, "life": 6.0},
	"salvo": {"n": "Salve de roquettes", "t": "rocket", "pel": 4, "dmg": 40, "cd": 1.4, "mag": 1, "ammo": 10, "rl": 2.2, "spd": 700, "spr": 7, "grav": 0.05, "rad": 52, "col": "#7a7f8a", "len": 34, "th": 11, "life": 4.0},
	"mortar": {"n": "Mortier", "t": "rocket", "dmg": 95, "cd": 1.5, "mag": 1, "ammo": 12, "rl": 2.4, "spd": 640, "grav": 1.0, "rad": 115, "col": "#5a5f6a", "len": 30, "th": 12, "life": 8.0},
	"nuke": {"n": "Mini-nuke", "t": "rocket", "dmg": 260, "cd": 2.5, "mag": 1, "ammo": 2, "rl": 3.0, "spd": 420, "grav": 0.05, "rad": 270, "col": "#e8c13a", "len": 34, "th": 12, "life": 8.0},
	"glauncher": {"n": "Lance-grenades", "t": "grenade", "dmg": 55, "cd": 0.55, "mag": 4, "ammo": 36, "rl": 2.2, "spd": 850, "grav": 1.0, "bnc": 0.45, "fuse": 1.8, "rad": 62, "col": "#7a5fa0", "len": 28, "th": 9},
	"grenade": {"n": "Grenade", "t": "grenade", "dmg": 65, "cd": 0.7, "mag": 1, "ammo": 12, "rl": 0.6, "spd": 620, "grav": 1.0, "bnc": 0.5, "fuse": 3.0, "rad": 82, "col": "#4a6b3a", "len": 8, "th": 8},
	"cluster": {"n": "Grenade à fragmentation", "t": "cluster", "kids": 6, "kid": "bomblet", "dmg": 45, "cd": 0.8, "mag": 1, "ammo": 8, "rl": 0.6, "spd": 600, "grav": 1.0, "bnc": 0.45, "fuse": 2.6, "rad": 70, "col": "#8a4a2a", "len": 8, "th": 9},
	"banana": {"n": "Bombe banane", "t": "cluster", "kids": 5, "kid": "banana2", "dmg": 60, "cd": 0.9, "mag": 1, "ammo": 5, "rl": 0.6, "spd": 600, "grav": 1.0, "bnc": 0.7, "fuse": 2.8, "rad": 85, "col": "#ffd83a", "len": 8, "th": 9},
	"holy": {"n": "Grenade sainte", "t": "grenade", "dmg": 170, "cd": 1.0, "mag": 1, "ammo": 3, "rl": 0.6, "spd": 560, "grav": 1.0, "bnc": 0.45, "fuse": 4.0, "rad": 160, "col": "#f2d34a", "len": 8, "th": 10},
	"dynamite": {"n": "Dynamite", "t": "dyn", "dmg": 130, "cd": 0.8, "mag": 1, "ammo": 6, "rl": 0.6, "spd": 140, "grav": 1.0, "fuse": 4.0, "rad": 125, "col": "#d03030", "len": 8, "th": 8},
	"mine": {"n": "Mine", "t": "mine", "dmg": 95, "cd": 0.8, "mag": 1, "ammo": 8, "rl": 0.6, "spd": 120, "grav": 1.0, "rad": 95, "col": "#707070", "len": 8, "th": 8},
	"flame": {"n": "Lance-flammes", "t": "flame", "dmg": 4, "cd": 0.035, "mag": 80, "ammo": 480, "rl": 2.5, "spd": 460, "spr": 8, "grav": -0.15, "life": 0.55, "auto": true, "col": "#ff7a1a", "len": 32, "th": 8, "kb": 15},
	"laser": {"n": "Laser", "t": "beam", "dmg": 5, "cd": 0.05, "mag": 100, "ammo": 500, "rl": 2.5, "range": 1100, "auto": true, "col": "#ff3355", "len": 28, "th": 6, "kb": 20},
	"tesla": {"n": "Arc électrique", "t": "beam", "dmg": 6, "cd": 0.05, "mag": 120, "ammo": 480, "rl": 2.6, "range": 230, "auto": true, "col": "#66aaff", "len": 26, "th": 6, "kb": 10},
	"railgun": {"n": "Railgun", "t": "beam", "pierce": true, "dmg": 85, "cd": 1.8, "mag": 1, "ammo": 16, "rl": 1.0, "range": 1500, "col": "#44ddff", "len": 40, "th": 7, "kb": 350},
	"plasma": {"n": "Plasma", "t": "plasma", "dmg": 30, "cd": 0.22, "mag": 14, "ammo": 112, "rl": 1.5, "spd": 700, "life": 2.2, "bnc": 1.0, "rad": 42, "auto": true, "col": "#66ffcc", "len": 26, "th": 7},
	"sheep": {"n": "Mouton explosif", "t": "sheep", "dmg": 95, "cd": 0.8, "mag": 1, "ammo": 5, "rl": 0.6, "spd": 90, "grav": 1.0, "fuse": 6.0, "rad": 100, "col": "#f4f4f4", "len": 8, "th": 10},
	"airstrike": {"n": "Frappe aérienne", "t": "flare", "dmg": 0, "cd": 1.0, "mag": 1, "ammo": 4, "rl": 0.6, "spd": 520, "grav": 1.0, "bnc": 0.2, "col": "#ff8a2a", "len": 8, "th": 8},
	"tele": {"n": "Téléporteur", "t": "tele", "cd": 0.8, "mag": 1, "ammo": 8, "rl": 0.5, "range": 450, "col": "#b06aff", "len": 24, "th": 7},
	"bat": {"n": "Batte", "t": "melee", "dmg": 30, "cd": 0.55, "mag": 1, "ammo": 1, "rl": 0.1, "inf": true, "kb": 650, "range": 52, "col": "#c89a5a", "len": 34, "th": 5},
	"katana": {"n": "Katana", "t": "melee", "dmg": 55, "cd": 0.45, "mag": 1, "ammo": 1, "rl": 0.1, "inf": true, "kb": 320, "range": 64, "col": "#c8d0dc", "len": 38, "th": 3},
	"hammer": {"n": "Marteau", "t": "melee", "dmg": 45, "cd": 0.8, "mag": 1, "ammo": 1, "rl": 0.1, "inf": true, "kb": 900, "range": 56, "col": "#8a8f99", "len": 34, "th": 6},
	# --- grenades lancées via le bouton Bombe (et le bouton Type) ---
	"sticky": {"n": "Grenade collante", "t": "grenade", "dmg": 75, "spd": 620, "grav": 1.0, "bnc": 0.0, "fuse": 3.0, "prox": true, "rad": 80, "col": "#e8c13a", "len": 8, "th": 8},
	"molotov": {"n": "Cocktail Molotov", "t": "grenade", "impact": true, "dmg": 15, "spd": 560, "grav": 1.0, "fuse": 6.0, "rad": 36, "kids": 7, "kid": "fire", "kspread": 1.3, "kmin": 100, "kmax": 260, "col": "#ff8a2a", "len": 8, "th": 8},
	"nailbomb": {"n": "Bombe à clous", "t": "grenade", "dmg": 30, "spd": 600, "grav": 1.0, "bnc": 0.4, "fuse": 2.4, "rad": 50, "kids": 16, "kid": "nail", "kspread": 3.14, "kmin": 450, "kmax": 700, "col": "#6a6f78", "len": 8, "th": 8},
	"impact": {"n": "Grenade à impact", "t": "grenade", "impact": true, "dmg": 70, "spd": 700, "grav": 1.0, "fuse": 6.0, "rad": 70, "col": "#c0392b", "len": 8, "th": 8},
	# --- armes internes (non ramassables) ---
	"bomblet": {"n": "Fragment", "t": "grenade", "dmg": 28, "grav": 1.0, "bnc": 0.4, "fuse": 1.0, "rad": 45, "col": "#8a4a2a", "len": 6, "th": 6},
	"banana2": {"n": "Banane", "t": "grenade", "dmg": 55, "grav": 1.0, "bnc": 0.7, "fuse": 1.2, "rad": 70, "col": "#ffd83a", "len": 6, "th": 7},
	"airmissile": {"n": "Missile", "t": "rocket", "dmg": 60, "spd": 500, "grav": 0.3, "rad": 62, "col": "#c0c0c0", "len": 20, "th": 7, "life": 6.0},
	"nail": {"n": "Clou", "t": "bullet", "dmg": 11, "spd": 600, "life": 0.5, "col": "#cfd3da", "len": 6, "th": 3, "kb": 40},
	"fire": {"n": "Feu", "t": "fire", "dmg": 6, "life": 4.0, "grav": 1.0, "col": "#ff7a1a", "len": 6, "th": 6},
}

# armes ramassables dans les caisses
const POOL := ["magnum", "uzi", "mp5", "ak", "m4", "lmg", "minigun", "shotgun", "spas", "doublebarrel", "dmr", "sniper", "crossbow", "shuriken", "bazooka", "rpg", "homing", "salvo", "mortar", "nuke", "glauncher", "grenade", "cluster", "banana", "holy", "dynamite", "mine", "flame", "laser", "tesla", "railgun", "plasma", "sheep", "airstrike", "tele", "katana", "hammer"]
const GG := ["pistol", "magnum", "mp5", "uzi", "ak", "m4", "spas", "dmr", "sniper", "crossbow", "shuriken", "bazooka", "rpg", "glauncher", "flame", "laser", "plasma", "railgun", "salvo", "katana"]
const GRENADES := ["grenade", "sticky", "molotov", "nailbomb", "impact"]


static func team_col(t: int) -> Color:
	match t:
		1:
			return Color("#e0453a")
		2:
			return Color("#3a8be0")
		_:
			return Color(1, 1, 1, 0)


static func col(s: String) -> Color:
	return Color(s)


static func key_index(k: String) -> int:
	return W.keys().find(k)


static func key_at(i: int) -> String:
	var ks := W.keys()
	return str(ks[clampi(i, 0, ks.size() - 1)])


static func random_weapon(bot: bool) -> String:
	var k: String = POOL[randi() % POOL.size()]
	if bot and (k == "tele" or k == "katana" or k == "hammer"):
		k = "ak"
	return k
