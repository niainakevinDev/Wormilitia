class_name Props
extends Node2D
## Éléments décoratifs posés sur les surfaces (herbe, arbres, tonneaux, torches...), sans collision.

var items: Array = []
var lights: Array = []
var theme := 0

const WOOD := Color("#74441f")
const WOOD2 := Color("#9a6238")
const M1 := Color("#3a404a")
const M2 := Color("#5b626e")
const LARGE := ["tree", "pine", "cactus", "lamp", "torch", "crystal", "spire", "flag", "antenna"]


func _kinds(t: int) -> Array:
	match t:
		0:
			return ["grass", "grass", "grass", "grass", "grass", "grass", "grass", "bush", "bush", "tree", "rock"]
		1:
			return ["snowmound", "snowmound", "snowmound", "pine", "pine", "rock", "grass"]
		2:
			return ["mushroom", "mushroom", "mushroom", "crystal", "crystal", "rock", "grass"]
		3:
			return ["cactus", "cactus", "rock", "rock", "grass", "grass", "grass"]
		4:
			return ["barrel", "barrel", "crate", "crate", "lamp", "antenna"]
		5:
			return ["rock", "rock", "rock", "antenna", "flag"]
		6:
			return ["fern", "fern", "fern", "bush", "bush", "tree", "tree", "grass", "grass", "grass"]
		7:
			return ["torch", "torch", "barrel", "crate", "rock", "grass", "grass"]
		_:
			return ["spire", "spire", "rock", "rock", "rock", "torch"]


func _small(t: int) -> String:
	if t == 4:
		return "barrel"
	if t == 5 or t == 8:
		return "rock"
	if t == 1:
		return "snowmound"
	return "grass"


func build(terrain: Terrain, theme_i: int) -> void:
	theme = theme_i
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242 + theme_i * 17
	var kinds := _kinds(theme_i)
	var mw := Defs.MAP_W
	var mh := Defs.MAP_H
	var sol := terrain.solid
	for x in range(8, mw - 8, 7):
		var run := 0
		for y in range(1, mh - 2):
			if sol[y * mw + x] == 1:
				if run >= 14 and sol[y * mw + x - 3] == 1 and sol[y * mw + x + 3] == 1 and sol[(y - 1) * mw + x - 3] == 0 and sol[(y - 1) * mw + x + 3] == 0:
					if rng.randf() < 0.55 and items.size() < 300:
						var k: String = kinds[rng.randi() % kinds.size()]
						if LARGE.has(k) and rng.randf() < 0.7:
							k = _small(theme_i)
						var pos := Vector2(x * Defs.TS + 1.5, y * Defs.TS + 1.0)
						items.append({"p": pos, "k": k, "h": rng.randf(), "h2": rng.randf()})
						if k == "torch":
							lights.append({"p": pos + Vector2(0, -22), "c": Color(1.0, 0.6, 0.2)})
						elif k == "lamp":
							lights.append({"p": pos + Vector2(0, -32), "c": Color(1.0, 0.9, 0.5)})
				run = 0
			else:
				run += 1
	queue_redraw()


func _gc() -> Color:
	match theme:
		1:
			return Color("#eaf4ff")
		2:
			return Color("#3ad0b0")
		3:
			return Color("#c8a050")
		6:
			return Color("#2f8a2a")
		7:
			return Color("#7a8a60")
		8:
			return Color("#4a2018")
		_:
			return Color("#4aa02a")


func _rc() -> Color:
	var cols := [Color("#7a7f86"), Color("#8fa0b8"), Color("#6a5a80"), Color("#a87a50"), Color("#6a7078"), Color("#8a8a96"), Color("#6a7060"), Color("#6a6670"), Color("#4a2a24")]
	return cols[theme % cols.size()]


func _draw() -> void:
	WeaponArt._a = 1.0
	for it in items:
		var o: Vector2 = it["p"]
		draw_set_transform(o, 0.0, Vector2.ONE)
		_prop(str(it["k"]), float(it["h"]), float(it["h2"]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _prop(k: String, h: float, h2: float) -> void:
	var gc := _gc()
	var s := 0.8 + h * 0.6
	match k:
		"grass":
			for i in 5:
				var dx := -5.0 + i * 2.5
				var lean := (h2 - 0.5) * 5.0 + (i - 2) * 0.8
				var top := Vector2(dx + lean, -(6.0 + h * 7.0 + float(i % 2) * 2.0))
				draw_line(Vector2(dx, 1), top, gc.darkened(0.55), 3.2)
				draw_line(Vector2(dx, 1), top, gc, 1.6)
		"flower":
			draw_line(Vector2(0, 1), Vector2(0, -9.0 - 4.0 * h), Color("#2a6a1a"), 1.6)
			var fc := [Color("#ff8ab8"), Color("#ffe14a"), Color("#ffffff"), Color("#ff9a3a")]
			WeaponArt.ring(self, Vector2(0, -10.0 - 4.0 * h), 2.8, fc[int(h2 * 3.99)])
		"bush":
			WeaponArt.ring(self, Vector2(-5, -5), 6.0 * s, gc.darkened(0.3))
			WeaponArt.ring(self, Vector2(5, -6), 7.0 * s, gc.darkened(0.2))
			WeaponArt.ring(self, Vector2(0, -9), 6.0 * s, gc.darkened(0.1))
		"tree":
			WeaponArt.box(self, Rect2(-3, -32.0 * s, 6, 33.0 * s), WOOD)
			WeaponArt.ring(self, Vector2(0, -46.0 * s), 17.0 * s, gc.darkened(0.4))
			WeaponArt.ring(self, Vector2(-13.0 * s, -34.0 * s), 12.0 * s, gc.darkened(0.1))
			WeaponArt.ring(self, Vector2(13.0 * s, -34.0 * s), 12.0 * s, gc)
			WeaponArt.ring(self, Vector2(0, -36.0 * s), 11.0 * s, gc.lightened(0.1))
		"pine":
			WeaponArt.box(self, Rect2(-2.5, -10, 5, 11), WOOD)
			for i in 3:
				var w := (20.0 - i * 4.5) * s
				var ty := -(9.0 + i * 15.0) * s
				WeaponArt.poly(self, PackedVector2Array([Vector2(-w, ty), Vector2(w, ty), Vector2(0, ty - 24.0 * s)]), Color("#2f6a4a"))
				draw_colored_polygon(PackedVector2Array([Vector2(-w * 0.5, ty - 12.0 * s), Vector2(w * 0.5, ty - 12.0 * s), Vector2(0, ty - 24.0 * s)]), Color(1, 1, 1, 0.9))
		"rock":
			var r := _rc()
			WeaponArt.poly(self, PackedVector2Array([Vector2(-9.0 * s, 1), Vector2(-6.0 * s, -7.0 * s), Vector2(0, -11.0 * s), Vector2(7.0 * s, -6.0 * s), Vector2(10.0 * s, 1)]), r)
			draw_line(Vector2(-3.0 * s, -8.0 * s), Vector2(2.0 * s, -9.5 * s), r.lightened(0.35), 1.4)
		"snowmound":
			CharArt.half(self, Vector2(0, 1), 7.0 + 7.0 * h, Color("#f4faff"))
		"mushroom":
			var mc := Color("#ff4aa8") if h2 > 0.5 else Color("#4ae8ff")
			draw_circle(Vector2(0, -9), 15.0, Color(mc.r, mc.g, mc.b, 0.12))
			WeaponArt.box(self, Rect2(-1.8, -7, 3.6, 8), Color("#e8e0c8"))
			CharArt.half(self, Vector2(0, -6), 5.5 + 4.0 * h, mc)
			draw_circle(Vector2(-2, -10), 1.0, Color.WHITE)
		"crystal":
			var cc := Color("#4ae8ff") if h2 > 0.5 else Color("#b06aff")
			draw_circle(Vector2(0, -14), 26.0 * s, Color(cc.r, cc.g, cc.b, 0.12))
			WeaponArt.poly(self, PackedVector2Array([Vector2(-5, 1), Vector2(-3, -17.0 * s), Vector2(0, -26.0 * s), Vector2(3, -17.0 * s), Vector2(5, 1)]), cc)
			WeaponArt.poly(self, PackedVector2Array([Vector2(5, 1), Vector2(6, -11.0 * s), Vector2(10, -16.0 * s), Vector2(12, 1)]), cc.darkened(0.25))
		"cactus":
			var cg := Color("#3a8a3a")
			WeaponArt.box(self, Rect2(-4, -26.0 * s, 8, 27.0 * s), cg)
			WeaponArt.box(self, Rect2(-12, -17.0 * s, 8, 4), cg)
			WeaponArt.box(self, Rect2(-12, -25.0 * s, 4, 12), cg)
			WeaponArt.box(self, Rect2(4, -12.0 * s, 8, 4), cg)
			WeaponArt.box(self, Rect2(8, -20.0 * s, 4, 12), cg)
		"barrel":
			var bc := Color("#b04a2a") if h2 > 0.5 else Color("#5a6a78")
			WeaponArt.box(self, Rect2(-6, -14, 12, 15), bc)
			draw_rect(Rect2(-6, -11, 12, 1.4), bc.darkened(0.5))
			draw_rect(Rect2(-6, -4, 12, 1.4), bc.darkened(0.5))
		"crate":
			WeaponArt.box(self, Rect2(-8, -15, 16, 16), WOOD2)
			draw_line(Vector2(-7, -14), Vector2(7, 0), WOOD.darkened(0.3), 1.4)
			draw_line(Vector2(7, -14), Vector2(-7, 0), WOOD.darkened(0.3), 1.4)
		"lamp":
			WeaponArt.box(self, Rect2(-1.6, -30, 3.2, 31), M2)
			draw_circle(Vector2(0, -32), 24.0, Color(1.0, 0.9, 0.5, 0.12))
			WeaponArt.ring(self, Vector2(0, -32), 4.2, Color("#ffe9a0"))
		"antenna":
			WeaponArt.box(self, Rect2(-1.2, -34, 2.4, 35), M2)
			WeaponArt.box(self, Rect2(-5, -24, 10, 2), M1)
			WeaponArt.ring(self, Vector2(0, -35), 2.4, Color("#ff3a2a"))
		"flag":
			WeaponArt.box(self, Rect2(-1.2, -34, 2.4, 35), Color("#cfd3da"))
			WeaponArt.poly(self, PackedVector2Array([Vector2(1, -34), Vector2(17, -30), Vector2(1, -22)]), Color("#e04a3a"))
		"torch":
			WeaponArt.box(self, Rect2(-1.6, -18, 3.2, 19), WOOD)
			WeaponArt.poly(self, PackedVector2Array([Vector2(-4.5, -18), Vector2(4.5, -18), Vector2(3, -22), Vector2(-3, -22)]), M1)
			draw_circle(Vector2(0, -26), 26.0, Color(1.0, 0.6, 0.2, 0.13))
			draw_colored_polygon(PackedVector2Array([Vector2(-3.5, -22), Vector2(-1, -30), Vector2(0, -26), Vector2(2, -33), Vector2(3.5, -22)]), Color(1.0, 0.5, 0.1, 0.95))
			draw_colored_polygon(PackedVector2Array([Vector2(-1.8, -22), Vector2(0, -28), Vector2(1.8, -22)]), Color(1.0, 0.9, 0.4, 0.95))
		"fern":
			for i in 6:
				var a := -PI * 0.5 + (float(i) - 2.5) * 0.38
				var tip := Vector2.from_angle(a) * (12.0 + 6.0 * h)
				draw_line(Vector2(0, 1), tip, gc.darkened(0.5), 3.2)
				draw_line(Vector2(0, 1), tip, gc.lightened(0.05 * i), 1.8)
		"spire":
			var sc := Color("#2a1612")
			WeaponArt.poly(self, PackedVector2Array([Vector2(-7, 1), Vector2(-3, -22.0 * s), Vector2(1, -32.0 * s), Vector2(5, -18.0 * s), Vector2(9, 1)]), sc)
			draw_line(Vector2(0, -2), Vector2(1, -22.0 * s), Color(1.0, 0.45, 0.1, 0.9), 1.6)
		_:
			pass
