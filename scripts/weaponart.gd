class_name WeaponArt
extends RefCounted
## Dessins détaillés des armes (acier, polymère, bois, éléments lumineux).
## Repère : (0,0) = poignée, le canon pointe vers +x, le haut est -y.

const OL := Color(0.04, 0.045, 0.06)
const M0 := Color("#22262d")
const M1 := Color("#3a404a")
const M2 := Color("#5b626e")
const M3 := Color("#9aa2af")
const WOOD := Color("#74441f")
const WOOD2 := Color("#9a6238")
const POLY := Color("#2c2f35")

static var _a := 1.0


static func c(col: Color) -> Color:
	return Color(col.r, col.g, col.b, col.a * _a)


static func poly(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	ci.draw_colored_polygon(pts, c(col))
	var o := PackedVector2Array(pts)
	o.append(pts[0])
	ci.draw_polyline(o, c(OL), 1.4)


static func box(ci: CanvasItem, r: Rect2, col: Color) -> void:
	ci.draw_rect(r.grow(1.2), c(OL))
	ci.draw_rect(r, c(col))
	ci.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, maxf(1.0, r.size.y * 0.3)), c(col.lightened(0.25)))
	ci.draw_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.75, r.size.x, maxf(0.8, r.size.y * 0.25)), c(col.darkened(0.3)))


static func ring(ci: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(p, r + 1.2, c(OL))
	ci.draw_circle(p, r, c(col))
	ci.draw_circle(p + Vector2(-r * 0.25, -r * 0.3), r * 0.35, c(col.lightened(0.35)))


static func glow(ci: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(p, r * 2.4, c(Color(col.r, col.g, col.b, 0.16)))
	ci.draw_circle(p, r * 1.5, c(Color(col.r, col.g, col.b, 0.35)))
	ci.draw_circle(p, r, c(col))
	ci.draw_circle(p, r * 0.45, c(Color(1, 1, 1, 0.9)))


static func line(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, w: float) -> void:
	ci.draw_line(a, b, c(OL), w + 2.4)
	ci.draw_line(a, b, c(col), w)


static func stock(ci: CanvasItem, col: Color, len: float = 14.0) -> void:
	poly(ci, PackedVector2Array([Vector2(0, -4), Vector2(-len * 0.4, -5), Vector2(-len, -2.5), Vector2(-len, 3.5), Vector2(-len * 0.35, 2.5), Vector2(0, 1.5)]), col)


static func grip(ci: CanvasItem, x: float, col: Color = POLY) -> void:
	poly(ci, PackedVector2Array([Vector2(x, 0), Vector2(x + 4.5, 0), Vector2(x + 3.5, 8.5), Vector2(x - 1.0, 7.5)]), col)


static func draw(ci: CanvasItem, key: String, flash: float, alpha: float, col_main: Color) -> void:
	_a = alpha
	match key:
		"pistol":
			grip(ci, 1.0)
			box(ci, Rect2(1, -2, 12, 3), M1)
			box(ci, Rect2(0, -6.5, 17, 5), M2)
			ci.draw_rect(Rect2(14, -8.5, 1.8, 2), c(M0))
			ci.draw_rect(Rect2(1, -8.2, 2, 1.8), c(M0))
			line(ci, Vector2(7, 1), Vector2(10, 4), M1, 1.2)
		"uzi":
			line(ci, Vector2(-1, -3), Vector2(-11, -3), M2, 1.4)
			line(ci, Vector2(-11, -3), Vector2(-11, 3), M2, 1.4)
			poly(ci, PackedVector2Array([Vector2(5, 1), Vector2(10, 1), Vector2(10, 13), Vector2(5, 13)]), M0)
			grip(ci, 0.5)
			box(ci, Rect2(0, -6.5, 17, 7), M1)
			box(ci, Rect2(3, -9, 10, 2.4), M2)
			box(ci, Rect2(17, -5, 4, 3.2), M0)
			ci.draw_rect(Rect2(9, -4.5, 6, 1), c(M0))
		"ak":
			stock(ci, WOOD, 14.0)
			poly(ci, PackedVector2Array([Vector2(5, 0), Vector2(10, 0), Vector2(13, 6), Vector2(12, 13), Vector2(7, 12), Vector2(6, 6)]), M0)
			grip(ci, 0.0, WOOD)
			box(ci, Rect2(0, -6.5, 13, 6.5), M1)
			box(ci, Rect2(1, -9, 11, 2.2), M2)
			box(ci, Rect2(13, -5.5, 11, 5.5), WOOD2)
			box(ci, Rect2(13, -8, 12, 1.8), M2)
			box(ci, Rect2(24, -4.5, 11, 2.6), M0)
			box(ci, Rect2(31, -7.5, 2, 3.4), M0)
			ci.draw_rect(Rect2(14, -3, 8, 0.9), c(Color(0, 0, 0, 0.4)))
		"shotgun":
			stock(ci, WOOD, 15.0)
			grip(ci, 0.0, WOOD)
			box(ci, Rect2(0, -6, 12, 6.5), M1)
			box(ci, Rect2(12, -5.2, 23, 2.8), M0)
			box(ci, Rect2(12, -2.2, 19, 2.4), M1)
			box(ci, Rect2(17, -2.6, 9, 4.2), WOOD2)
			ci.draw_circle(Vector2(34, -6.5), 1.0, c(M3))
			ci.draw_rect(Rect2(5, -8, 6, 1.6), c(M2))
		"sniper":
			poly(ci, PackedVector2Array([Vector2(0, -4), Vector2(-7, -6), Vector2(-17, -3), Vector2(-17, 4), Vector2(-6, 3), Vector2(0, 1.5)]), POLY)
			ci.draw_rect(Rect2(-14, -4.6, 7, 1.4), c(Color("#4a505a")))
			poly(ci, PackedVector2Array([Vector2(6, 1), Vector2(10, 1), Vector2(10, 7), Vector2(6, 7)]), M0)
			grip(ci, 0.0)
			box(ci, Rect2(0, -6, 14, 6.5), M1)
			box(ci, Rect2(14, -4.6, 22, 2.4), M0)
			box(ci, Rect2(36, -5.8, 5, 4.8), M2)
			ci.draw_rect(Rect2(38, -6.6, 0.9, 6.6), c(M0))
			box(ci, Rect2(6, -13, 18, 5.5), M0)
			ci.draw_circle(Vector2(6, -10.2), 3.4, c(M1))
			ci.draw_circle(Vector2(24, -10.2), 2.8, c(M1))
			ci.draw_circle(Vector2(24.8, -10.2), 1.6, c(Color("#4a8ae8")))
			box(ci, Rect2(9, -8, 2.4, 2.6), M2)
			box(ci, Rect2(19, -8, 2.4, 2.6), M2)
			line(ci, Vector2(28, -2), Vector2(25, 7), M1, 1.5)
			line(ci, Vector2(30, -2), Vector2(33, 7), M1, 1.5)
		"minigun":
			grip(ci, 1.0)
			ring(ci, Vector2(6, 11), 7.0, M0)
			line(ci, Vector2(8, 5), Vector2(10, 0), M2, 1.6)
			box(ci, Rect2(0, -10, 13, 14), M1)
			box(ci, Rect2(-7, -6, 7, 3), M2)
			for k in 3:
				box(ci, Rect2(13, -9 + k * 4.2, 21, 2.6), M2 if k != 1 else M3)
			box(ci, Rect2(22, -10.5, 3, 14), M1)
			box(ci, Rect2(32, -10.5, 4, 14), M0)
			glow(ci, Vector2(5, -6), 1.2, Color("#ff3a2a"))
		"crossbow":
			box(ci, Rect2(-10, -3, 32, 5), WOOD)
			box(ci, Rect2(0, -5.5, 24, 2.4), M1)
			grip(ci, 2.0, WOOD)
			line(ci, Vector2(21, -1), Vector2(27, -13), M0, 3.0)
			line(ci, Vector2(21, 1), Vector2(27, 13), M0, 3.0)
			ci.draw_line(Vector2(27, -13), Vector2(9, 0), c(Color(0.9, 0.9, 0.8)), 0.9)
			ci.draw_line(Vector2(27, 13), Vector2(9, 0), c(Color(0.9, 0.9, 0.8)), 0.9)
			line(ci, Vector2(3, -6.5), Vector2(25, -6.5), M3, 1.6)
			poly(ci, PackedVector2Array([Vector2(25, -8.5), Vector2(29, -6.5), Vector2(25, -4.5)]), M3)
		"bazooka", "homing":
			var tube := Color("#52703a") if key == "bazooka" else Color("#8a3a3a")
			grip(ci, 6.0)
			grip(ci, 18.0)
			box(ci, Rect2(-13, -7, 44, 11.5), tube)
			box(ci, Rect2(-16, -8.5, 4, 14.5), M1)
			box(ci, Rect2(28, -8.5, 4, 14.5), M1)
			box(ci, Rect2(5, -7.4, 2.6, 12.3), M0)
			box(ci, Rect2(17, -7.4, 2.6, 12.3), M0)
			poly(ci, PackedVector2Array([Vector2(30, -3.5), Vector2(37, 0), Vector2(30, 3.5)]), Color("#cc3a2a"))
			if key == "bazooka":
				box(ci, Rect2(8, -11.5, 8, 3.2), M1)
				line(ci, Vector2(12, -11.5), Vector2(12, -14), M3, 1.2)
			else:
				poly(ci, PackedVector2Array([Vector2(8, -8), Vector2(19, -8), Vector2(17, -14), Vector2(10, -14)]), M2)
				line(ci, Vector2(13, -14), Vector2(13, -17), M3, 1.2)
				glow(ci, Vector2(13, -17.5), 1.4, Color("#44ff66"))
		"glauncher":
			stock(ci, POLY, 9.0)
			grip(ci, 1.0)
			box(ci, Rect2(14, -6, 15, 8), M0)
			box(ci, Rect2(27, -7, 3, 10), M2)
			ring(ci, Vector2(9, -1), 8.0, M1)
			for k in 6:
				var a := TAU * float(k) / 6.0
				ci.draw_circle(Vector2(9, -1) + Vector2.from_angle(a) * 4.6, 1.5, c(M0))
			box(ci, Rect2(0, -10, 24, 2.4), M2)
		"flame":
			ring(ci, Vector2(-4, 9), 6.0, Color("#b0382a"))
			ci.draw_rect(Rect2(-6, 5.5, 4, 1.6), c(Color("#ffd24a")))
			line(ci, Vector2(0, 2), Vector2(-3, 7), M2, 1.8)
			grip(ci, 3.0)
			box(ci, Rect2(0, -7, 14, 10), M1)
			box(ci, Rect2(14, -4, 16, 5), M2)
			box(ci, Rect2(28, -5.5, 4, 8), M0)
			glow(ci, Vector2(33, -1.5), 1.6, Color("#ff9a2a"))
		"laser":
			grip(ci, 2.0)
			poly(ci, PackedVector2Array([Vector2(-4, -3), Vector2(5, -7), Vector2(20, -6), Vector2(27, -3), Vector2(27, 2), Vector2(6, 3), Vector2(-3, 5)]), M1)
			ci.draw_line(Vector2(4, -2.5), Vector2(23, -2.5), c(col_main), 1.8)
			ci.draw_rect(Rect2(8, 0, 6, 1.2), c(M0))
			ring(ci, Vector2(27, -0.5), 3.2, M0)
			glow(ci, Vector2(28, -0.5), 1.8, col_main)
			box(ci, Rect2(-2, -6, 5, 3), M2)
		"railgun":
			grip(ci, 2.0)
			stock(ci, POLY, 10.0)
			box(ci, Rect2(-2, -7, 14, 11), M1)
			box(ci, Rect2(10, -8, 31, 2.6), M2)
			box(ci, Rect2(10, 2, 31, 2.6), M2)
			ci.draw_line(Vector2(12, -3), Vector2(40, -3), c(Color(col_main.r, col_main.g, col_main.b, 0.9)), 1.6)
			for k in 3:
				box(ci, Rect2(15 + k * 8, -9.5, 2.6, 15), M0)
				glow(ci, Vector2(16.3 + k * 8, -3), 1.0, col_main)
			glow(ci, Vector2(2, -2), 2.0, col_main)
		"plasma":
			grip(ci, 2.0)
			box(ci, Rect2(0, -6, 10, 7.5), M1)
			box(ci, Rect2(17, -4, 10, 5), M2)
			poly(ci, PackedVector2Array([Vector2(17, -4), Vector2(21, -9), Vector2(24, -4)]), M1)
			poly(ci, PackedVector2Array([Vector2(17, 1), Vector2(21, 6), Vector2(24, 1)]), M1)
			glow(ci, Vector2(13, -2.5), 5.0, col_main)
		"drill":
			grip(ci, 2.0)
			box(ci, Rect2(-2, -7, 13, 10), M1)
			box(ci, Rect2(-8, -4, 6, 4), M2)
			poly(ci, PackedVector2Array([Vector2(11, -6), Vector2(31, -0.5), Vector2(11, 5)]), M3)
			for k in 4:
				var x := 14.0 + k * 4.5
				ci.draw_line(Vector2(x, -5.0 + k * 1.2), Vector2(x + 2.5, 4.0 - k * 1.1), c(M0), 1.3)
		"tele":
			grip(ci, 2.0)
			box(ci, Rect2(0, -6, 13, 8), M1)
			box(ci, Rect2(13, -8.5, 10, 2.4), M2)
			box(ci, Rect2(13, 2.5, 10, 2.4), M2)
			glow(ci, Vector2(18, -1.5), 3.6, col_main)
			ci.draw_arc(Vector2(18, -1.5), 6.0, 0.0, TAU, 16, c(Color(col_main.r, col_main.g, col_main.b, 0.7)), 1.2)
		"bat":
			poly(ci, PackedVector2Array([Vector2(-1, -1.8), Vector2(22, -2.2), Vector2(34, -5.0), Vector2(35, 1.8), Vector2(22, 1.0), Vector2(-1, 1.8)]), WOOD2)
			ci.draw_line(Vector2(6, -1.2), Vector2(30, -3.4), c(Color(1, 1, 1, 0.25)), 1.0)
			box(ci, Rect2(0, -2.0, 9, 4.0), POLY)
			ring(ci, Vector2(-1.5, 0), 2.6, M1)
			ci.draw_circle(Vector2(29, -4.4), 0.8, c(M3))
			ci.draw_circle(Vector2(32, -3.2), 0.8, c(M3))
		"grenade", "cluster", "holy", "bomblet", "banana2", "banana":
			if key == "banana" or key == "banana2":
				ci.draw_arc(Vector2(10, 0), 8.0, 0.4, 2.7, 10, c(OL), 6.4)
				ci.draw_arc(Vector2(10, 0), 8.0, 0.4, 2.7, 10, c(Color("#ffd83a")), 4.2)
				ci.draw_arc(Vector2(10, -1), 7.0, 0.7, 2.2, 8, c(Color(1, 1, 0.8, 0.7)), 1.2)
			else:
				var gc := Color("#4a6b3a")
				if key == "cluster" or key == "bomblet":
					gc = Color("#8a4a2a")
				elif key == "holy":
					gc = Color("#f2d34a")
				ring(ci, Vector2(10, 0), 6.5, gc)
				ci.draw_line(Vector2(4, 0), Vector2(16, 0), c(gc.darkened(0.45)), 0.9)
				ci.draw_line(Vector2(10, -6), Vector2(10, 6), c(gc.darkened(0.45)), 0.9)
				box(ci, Rect2(8, -10.5, 4, 3.4), M2)
				line(ci, Vector2(12, -9.5), Vector2(17, -6), M3, 1.2)
				ci.draw_arc(Vector2(15, -11), 2.2, 0.0, TAU, 8, c(M3), 1.0)
				if key == "holy":
					ci.draw_rect(Rect2(9.3, -3.5, 1.5, 7), c(Color.WHITE))
					ci.draw_rect(Rect2(7.3, -1.5, 5.5, 1.5), c(Color.WHITE))
		"dynamite":
			for k in 3:
				box(ci, Rect2(3.0 + k * 4.2, -6.5, 3.8, 13), Color("#c02a2a"))
			box(ci, Rect2(2, -1.5, 14, 3.2), Color("#e8e2c8"))
			line(ci, Vector2(10, -7), Vector2(14, -11), Color("#d8c070"), 1.0)
			glow(ci, Vector2(14.5, -11.5), 1.4, Color("#ffcc33"))
		"mine":
			box(ci, Rect2(2, -2, 16, 5), M1)
			ci.draw_circle(Vector2(10, -2), 5.6, c(OL))
			ci.draw_circle(Vector2(10, -2), 4.6, c(M2))
			glow(ci, Vector2(10, -3), 1.2, Color("#ff3a2a"))
		"sheep":
			for o in [Vector2(5, -2), Vector2(10, -4), Vector2(15, -2), Vector2(8, 1), Vector2(13, 1)]:
				ci.draw_circle(o, 4.6, c(OL))
			for o in [Vector2(5, -2), Vector2(10, -4), Vector2(15, -2), Vector2(8, 1), Vector2(13, 1)]:
				ci.draw_circle(o, 3.8, c(Color("#f4f4f4")))
			ring(ci, Vector2(19, 0), 2.8, Color("#33333a"))
		"airstrike":
			box(ci, Rect2(3, -5, 15, 10), Color("#c0502a"))
			box(ci, Rect2(5, -7, 3, 3), M1)
			line(ci, Vector2(15, -5), Vector2(19, -13), M3, 1.2)
			glow(ci, Vector2(19.5, -13.5), 1.6, Color("#ff8a2a"))
			ci.draw_rect(Rect2(5, -2, 9, 1.4), c(Color("#ffd24a")))
		"magnum":
			grip(ci, 1.0, WOOD)
			box(ci, Rect2(0, -5.5, 10, 6.5), M2)
			ring(ci, Vector2(10, -2.5), 4.8, M1)
			for k in 5:
				ci.draw_circle(Vector2(10, -2.5) + Vector2.from_angle(TAU * float(k) / 5.0) * 2.6, 0.8, c(M0))
			box(ci, Rect2(14, -7, 11, 4.6), M2)
			box(ci, Rect2(14, -8.6, 10, 1.6), M0)
			ci.draw_rect(Rect2(22, -9.8, 1.8, 2), c(M0))
		"mp5":
			box(ci, Rect2(-8, -4.5, 8, 2), M2)
			poly(ci, PackedVector2Array([Vector2(6, 1), Vector2(11, 1), Vector2(11, 15), Vector2(6, 15)]), M0)
			grip(ci, 0.5)
			box(ci, Rect2(0, -6.5, 15, 7), M1)
			box(ci, Rect2(15, -5.5, 9, 5.5), M0)
			box(ci, Rect2(24, -4, 4, 3), M2)
			box(ci, Rect2(3, -9.2, 9, 2.4), M2)
			ci.draw_rect(Rect2(17, -4, 5, 0.9), c(M2))
		"m4":
			stock(ci, POLY, 15.0)
			poly(ci, PackedVector2Array([Vector2(6, 0), Vector2(11, 0), Vector2(12, 7), Vector2(11, 14), Vector2(6, 13)]), M0)
			grip(ci, 0.0)
			box(ci, Rect2(0, -6.5, 14, 6.5), M1)
			box(ci, Rect2(1, -9, 12, 2.2), M0)
			box(ci, Rect2(4, -13, 9, 4), M0)
			ci.draw_circle(Vector2(12, -11), 1.5, c(Color("#ff3a2a")))
			box(ci, Rect2(14, -5.8, 13, 5.8), M0)
			for k in 4:
				ci.draw_rect(Rect2(16 + k * 3, -7.2, 1.1, 1.4), c(M3))
			box(ci, Rect2(27, -4.4, 7, 2.4), M2)
			box(ci, Rect2(32, -5.4, 3.5, 4.4), M0)
		"lmg":
			stock(ci, POLY, 13.0)
			grip(ci, 1.0)
			box(ci, Rect2(4, 3, 13, 11), Color("#4a5a38"))
			line(ci, Vector2(10, 3), Vector2(8, -2), M3, 1.4)
			box(ci, Rect2(0, -8, 17, 10), M1)
			line(ci, Vector2(4, -9), Vector2(14, -9), M2, 2.0)
			box(ci, Rect2(17, -6.5, 14, 6), M1)
			for k in 4:
				ci.draw_circle(Vector2(20 + k * 3.2, -3.5), 0.9, c(M0))
			box(ci, Rect2(31, -5, 7, 3), M0)
			line(ci, Vector2(28, -1), Vector2(25, 8), M1, 1.5)
			line(ci, Vector2(30, -1), Vector2(33, 8), M1, 1.5)
		"spas":
			stock(ci, POLY, 11.0)
			grip(ci, 0.0, POLY)
			box(ci, Rect2(0, -6, 12, 6.5), M1)
			box(ci, Rect2(12, -5.2, 21, 2.6), M0)
			box(ci, Rect2(12, -2.4, 18, 2.4), M1)
			box(ci, Rect2(15, -2.8, 9, 4.4), POLY)
			ci.draw_rect(Rect2(13, -7.4, 14, 1.6), c(M2))
		"doublebarrel":
			stock(ci, WOOD, 14.0)
			grip(ci, 0.0, WOOD)
			box(ci, Rect2(0, -6.5, 11, 7.5), M1)
			box(ci, Rect2(11, -6.4, 21, 2.8), M2)
			box(ci, Rect2(11, -3.5, 21, 2.8), M2)
			box(ci, Rect2(13, -0.8, 12, 3.6), WOOD2)
			ci.draw_circle(Vector2(3, -8), 1.3, c(M3))
		"dmr":
			poly(ci, PackedVector2Array([Vector2(0, -4), Vector2(-7, -6), Vector2(-15, -3), Vector2(-15, 4), Vector2(-6, 3), Vector2(0, 1.5)]), POLY)
			poly(ci, PackedVector2Array([Vector2(6, 1), Vector2(10, 1), Vector2(10, 9), Vector2(6, 9)]), M0)
			grip(ci, 0.0)
			box(ci, Rect2(0, -6, 14, 6.5), M1)
			box(ci, Rect2(14, -4.8, 18, 2.6), M0)
			box(ci, Rect2(32, -5.6, 6, 4.4), M2)
			box(ci, Rect2(5, -11.5, 13, 4.2), M0)
			ci.draw_circle(Vector2(18, -9.4), 2.0, c(Color("#4a8ae8")))
			box(ci, Rect2(8, -7.6, 2.2, 2), M2)
		"shuriken":
			var st := PackedVector2Array()
			for k in 8:
				var rr := 8.5 if k % 2 == 0 else 2.6
				st.append(Vector2(11, 0) + Vector2.from_angle(TAU * float(k) / 8.0 + 0.4) * rr)
			poly(ci, st, M3)
			ci.draw_circle(Vector2(11, 0), 1.6, c(M0))
		"rpg":
			grip(ci, 6.0)
			box(ci, Rect2(-16, -6.5, 4, 12), M1)
			box(ci, Rect2(-12, -5, 31, 9), Color("#6a7a4a"))
			box(ci, Rect2(6, -5.4, 2.4, 9.8), M0)
			poly(ci, PackedVector2Array([Vector2(19, -6.5), Vector2(27, -8.5), Vector2(36, -0.5), Vector2(27, 7.5), Vector2(19, 5.5)]), Color("#7a8a4a"))
			poly(ci, PackedVector2Array([Vector2(31, -4), Vector2(37, -0.5), Vector2(31, 3)]), Color("#cc3a2a"))
			box(ci, Rect2(4, -9.5, 7, 3), M1)
		"salvo":
			grip(ci, 8.0)
			box(ci, Rect2(-10, -10, 40, 19), Color("#5a606c"))
			box(ci, Rect2(-10, -10, 4, 19), M1)
			for gy in [-5.0, 4.0]:
				for gx in [18.0, 27.0]:
					ci.draw_circle(Vector2(gx, gy), 3.8, c(OL))
					ci.draw_circle(Vector2(gx, gy), 2.8, c(Color("#c0392b")))
			box(ci, Rect2(2, -13, 8, 3), M0)
		"mortar":
			line(ci, Vector2(4, 5), Vector2(-4, 14), M1, 2.0)
			line(ci, Vector2(14, 5), Vector2(22, 14), M1, 2.0)
			box(ci, Rect2(-6, -9, 28, 15), Color("#5a606c"))
			box(ci, Rect2(-8, -10, 4, 17), M1)
			box(ci, Rect2(20, -10, 4, 17), M0)
			ring(ci, Vector2(26, -2), 4.5, Color("#c0392b"))
			box(ci, Rect2(6, -12, 8, 3), M2)
		"nuke":
			grip(ci, 8.0)
			box(ci, Rect2(-16, -9, 42, 16), Color("#e8c13a"))
			for k in 4:
				ci.draw_rect(Rect2(-12 + k * 8, -9, 3.6, 16), c(Color("#1c1c20")))
			ring(ci, Vector2(8, -1), 4.6, Color("#1c1c20"))
			ci.draw_circle(Vector2(8, -1), 2.2, c(Color("#e8c13a")))
			poly(ci, PackedVector2Array([Vector2(26, -9), Vector2(36, -6), Vector2(42, -1), Vector2(36, 4), Vector2(26, 7)]), Color("#c02a2a"))
			glow(ci, Vector2(-14, -1), 2.2, Color("#ff9a2a"))
		"tesla":
			grip(ci, 2.0)
			box(ci, Rect2(0, -6, 12, 8), M1)
			for k in 3:
				box(ci, Rect2(13 + k * 5.0, -8, 2.6, 12), Color("#9a6a3a"))
			ci.draw_line(Vector2(12, -2), Vector2(26, -2), c(M2), 1.6)
			glow(ci, Vector2(27, -2), 2.6, col_main)
			ci.draw_polyline(PackedVector2Array([Vector2(28, -2), Vector2(31, -6), Vector2(33, -1), Vector2(36, -5)]), c(Color(0.7, 0.9, 1.0)), 1.4)
		"katana":
			ci.draw_circle(Vector2(8, 0), 3.4, c(OL))
			ci.draw_circle(Vector2(8, 0), 2.4, c(M0))
			box(ci, Rect2(-8, -1.9, 16, 3.8), Color("#1c1c20"))
			for k in 4:
				ci.draw_rect(Rect2(-6 + k * 3.6, -0.8, 1.6, 1.6), c(Color("#c0392b")))
			poly(ci, PackedVector2Array([Vector2(10, -1.4), Vector2(36, -2.0), Vector2(44, -0.4), Vector2(36, 0.8), Vector2(10, 1.4)]), M3)
			ci.draw_line(Vector2(12, -0.4), Vector2(38, -1.0), c(Color(1, 1, 1, 0.8)), 0.8)
		"hammer":
			box(ci, Rect2(-2, -1.6, 28, 3.2), WOOD2)
			box(ci, Rect2(22, -8.5, 13, 17), M1)
			box(ci, Rect2(22, -8.5, 4, 17), M2)
			box(ci, Rect2(31, -8.5, 4, 17), M0)
			box(ci, Rect2(-3, -2.0, 7, 4), POLY)
		_:
			box(ci, Rect2(0, -3, 16, 6), M1)
	if flash > 0.0:
		var L := float(Defs.W[key].get("len", 14)) + 2.0
		var star := PackedVector2Array()
		for k in 8:
			var a2 := TAU * float(k) / 8.0
			var rr := 11.0 if k % 2 == 0 else 4.0
			star.append(Vector2(L, 0) + Vector2.from_angle(a2) * rr * Vector2(1.5, 0.9))
		ci.draw_colored_polygon(star, c(Color(1.0, 0.8, 0.25, 0.95)))
		ci.draw_circle(Vector2(L, 0), 3.5, c(Color(1, 1, 0.9, 1)))
