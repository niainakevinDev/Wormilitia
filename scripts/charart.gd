class_name CharArt
extends RefCounted
## Dessin procédural des personnages, chapeaux et armes.


const OL := Color(0.05, 0.05, 0.08, 1.0)


static func half(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(13):
		var a := PI + PI * float(i) / 12.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	ci.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	ci.draw_polyline(pts, OL * Color(1, 1, 1, col.a), 1.6)


static func orect(ci: CanvasItem, r: Rect2, col: Color) -> void:
	ci.draw_rect(r.grow(1.5), OL * Color(1, 1, 1, col.a))
	ci.draw_rect(r, col)


static func ocirc(ci: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(p, r + 1.6, OL * Color(1, 1, 1, col.a))
	ci.draw_circle(p, r, col)


static func oline(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, w: float) -> void:
	ci.draw_line(a, b, OL * Color(1, 1, 1, col.a), w + 3.0)
	ci.draw_line(a, b, col, w)


static func hat(ci: CanvasItem, h: String, acc: Color, body: Color, m: Color) -> void:
	var hc := Vector2(0, -36)
	match h:
		"helmet":
			half(ci, hc + Vector2(0, -1), 10.5, acc)
			ci.draw_rect(Rect2(-10.5, -38, 21, 3), acc.darkened(0.3))
		"cap":
			half(ci, hc + Vector2(0, -1), 9.8, acc)
			ci.draw_rect(Rect2(3, -38, 12, 3), acc.darkened(0.25))
		"crown":
			var g := Color("#ffd34a") * m
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-7, -43), Vector2(-8, -53), Vector2(-3.5, -48), Vector2(0, -55), Vector2(3.5, -48), Vector2(8, -53), Vector2(7, -43)]), g)
			ci.draw_circle(Vector2(0, -47), 1.7, Color("#e04b4b") * m)
		"horns":
			var hc2 := Color("#9a9a9a") * m
			half(ci, hc + Vector2(0, -1), 10.2, hc2)
			var w := Color("#f0ead8") * m
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-8, -41), Vector2(-15, -54), Vector2(-4, -44)]), w)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(8, -41), Vector2(15, -54), Vector2(4, -44)]), w)
		"headband":
			ci.draw_rect(Rect2(-9.8, -41, 19.6, 3.5), acc)
			ci.draw_line(Vector2(-9, -39), Vector2(-17, -36), acc, 2.5)
			ci.draw_line(Vector2(-9, -39), Vector2(-16, -41), acc, 2.5)
		"bandana":
			ci.draw_rect(Rect2(-9.8, -42, 19.6, 4), acc)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-9, -42), Vector2(-16, -38), Vector2(-10, -36)]), acc)
		"mohawk":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-6, -43), Vector2(-5, -52), Vector2(-2, -45), Vector2(0, -55), Vector2(2, -45), Vector2(5, -52), Vector2(6, -43)]), acc)
		"cowboy":
			var b := Color("#8a5a2b") * m
			ci.draw_rect(Rect2(-15, -43, 30, 3), b)
			ci.draw_rect(Rect2(-7, -53, 14, 11), b)
			ci.draw_rect(Rect2(-7, -45, 14, 2), b.darkened(0.4))
		"santa":
			var r := Color("#d02a2a") * m
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-9.5, -42), Vector2(9.5, -42), Vector2(12, -56), Vector2(4, -54)]), r)
			ci.draw_rect(Rect2(-10, -44, 20, 4), Color.WHITE * m)
			ci.draw_circle(Vector2(12, -56), 3.2, Color.WHITE * m)
		"pirate":
			var k := Color("#1b1b1b") * m
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-13, -41), Vector2(0, -54), Vector2(13, -41), Vector2(0, -44)]), k)
			ci.draw_circle(Vector2(0, -47), 2.0, Color.WHITE * m)
			ci.draw_circle(Vector2(5, -36), 3.0, k)
		"antenna":
			ci.draw_line(Vector2(0, -44), Vector2(0, -54), acc.darkened(0.3), 1.8)
			ci.draw_circle(Vector2(0, -55), 2.8, acc)
		"tophat":
			var t := Color("#1d1d26") * m
			ci.draw_rect(Rect2(-11, -43, 22, 3), t)
			ci.draw_rect(Rect2(-6.5, -58, 13, 15), t)
			ci.draw_rect(Rect2(-6.5, -47, 13, 3), acc)
		"beret":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-11, -42), Vector2(-6, -50), Vector2(8, -50), Vector2(13, -43), Vector2(0, -41)]), body)
			ci.draw_circle(Vector2(0, -51), 1.5, body.darkened(0.3))
		"tactical":
			var hc3 := acc.darkened(0.2)
			half(ci, Vector2(0, -37.5), 10.8, hc3)
			ci.draw_rect(Rect2(-10.6, -39.5, 21.2, 3.2), acc.darkened(0.5))
			orect(ci, Rect2(2, -47, 8.5, 5.5), Color("#23262c") * m)
			ci.draw_circle(Vector2(6.2, -44.2), 2.0, Color("#5aff7a") * m)
			ci.draw_line(Vector2(-9.5, -36), Vector2(-6, -29), Color("#15151a") * m, 1.3)
		"heavy":
			half(ci, Vector2(0, -37.5), 11.6, acc.darkened(0.4))
			ci.draw_rect(Rect2(-11.4, -37.5, 5.5, 10.0), acc.darkened(0.4))
			ci.draw_rect(Rect2(6.0, -37.5, 5.4, 9.0), acc.darkened(0.4))
			ci.draw_rect(Rect2(-3.0, -41.0, 14.0, 2.4), Color("#0e1014") * m)
			ci.draw_rect(Rect2(-3.0, -41.0, 14.0, 1.0), acc.lightened(0.3))
			for k in 4:
				ci.draw_line(Vector2(6.5 + k * 1.2, -36), Vector2(6.5 + k * 1.2, -29), Color("#15151a") * m, 1.0)
		"visor":
			half(ci, Vector2(0, -37.5), 11.2, acc.darkened(0.45))
			ci.draw_rect(Rect2(-10.8, -37.5, 5.0, 9.0), acc.darkened(0.45))
			var vp2 := PackedVector2Array([Vector2(-5.5, -44), Vector2(10.5, -44), Vector2(11.4, -33.5), Vector2(-5.5, -33.5)])
			ci.draw_colored_polygon(vp2, Color("#0e1014") * m)
			ci.draw_rect(Rect2(-3, -41, 14, 2.6), acc.lightened(0.35))
			ci.draw_rect(Rect2(-3, -41, 14, 2.6), Color(1, 1, 1, 0.0))
			ci.draw_line(Vector2(-5.5, -44), Vector2(10.5, -44), Color("#05060a") * m, 1.5)
		"gasmask":
			half(ci, Vector2(0, -37.5), 10.6, acc.darkened(0.55))
			ocirc(ci, Vector2(6, -32.5), 5.8, Color("#3a4034") * m)
			ocirc(ci, Vector2(11.5, -31.5), 3.4, Color("#23262c") * m)
			ocirc(ci, Vector2(-1.5, -38.5), 3.4, Color("#101214") * m)
			ocirc(ci, Vector2(6.5, -38.5), 3.4, Color("#101214") * m)
			ci.draw_circle(Vector2(-1.5, -38.5), 1.6, acc.lightened(0.3))
			ci.draw_circle(Vector2(6.5, -38.5), 1.6, acc.lightened(0.3))
			ci.draw_line(Vector2(-10, -39), Vector2(11, -41), Color("#15151a") * m, 2.0)
		"skull":
			var bk := Color("#14141a") * m
			half(ci, Vector2(0, -37.5), 10.6, bk)
			ci.draw_rect(Rect2(-10, -43, 20, 3), bk)
			ci.draw_rect(Rect2(-9.5, -34, 19, 7), bk)
			for k in 5:
				ci.draw_rect(Rect2(-6.5 + k * 3.0, -33, 1.7, 4.5), Color("#e8e8e0") * m)
			ci.draw_line(Vector2(-7, -34), Vector2(9, -34), Color("#e8e8e0") * m, 1.0)
			ci.draw_line(Vector2(-6, -42.5), Vector2(10, -41), acc, 1.8)
		"hood":
			var hd := Color("#15151c") * m
			half(ci, Vector2(0, -37), 12.2, hd)
			ci.draw_rect(Rect2(-12.2, -37, 5.5, 11), hd)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-12, -28), Vector2(-3, -26), Vector2(-7, -36)]), hd)
			ci.draw_rect(Rect2(-6.5, -44, 18, 8), Color(0, 0, 0, 0.6))
			ci.draw_circle(Vector2(4.8, -38.5), 1.6, acc.lightened(0.5))
			ci.draw_circle(Vector2(-2.6, -38.5), 1.3, acc.lightened(0.5))
		"ninja":
			var n := Color("#1c1c24") * m
			ci.draw_rect(Rect2(-9.8, -43, 19.6, 4), n)
			ci.draw_rect(Rect2(-9.8, -32, 19.6, 5), n)
			ci.draw_line(Vector2(-9, -41), Vector2(-17, -38), n, 2.5)
		_:
			pass


static func weapon(ci: CanvasItem, key: String, flash: float, m: Color) -> void:
	var w: Dictionary = Defs.W[key]
	var col: Color = Defs.col(str(w.get("col", "#cccccc")))
	WeaponArt.draw(ci, key, flash, m.a, col)


static func draw(ci: CanvasItem, sk: int, facing: int, aim: Vector2, walk: float, moving: bool, air: bool, wkey: String, flash: float, alpha: float, origin: Vector2, sc: float, jet: bool, team_col: Color = Color(0, 0, 0, 0)) -> void:
	var s: Dictionary = Defs.SKINS[sk % Defs.SKINS.size()]
	var m := Color(1, 1, 1, alpha)
	var body: Color = Defs.col(str(s["body"])) * m
	var acc: Color = Defs.col(str(s["acc"])) * m
	var skin: Color = Defs.col(str(s["skin"])) * m
	if team_col.a > 0.0:
		body = body.lerp(team_col * m, 0.5)
		acc = acc.lerp(team_col * m, 0.7)
	var vest := body.darkened(0.35)
	var pants := body.darkened(0.55)
	var boot := Color("#1b1d22") * m
	var metal := Color("#5b626e") * m
	ci.draw_set_transform(origin, 0.0, Vector2(facing * sc, sc))
	var sw := 0.0
	if air:
		sw = 3.5
	elif moving:
		sw = sin(walk * 14.0) * 6.0
	# jambes + bottes propulseurs
	for side in [-1.0, 1.0]:
		var off: float = sw * side
		var hip := Vector2(3.0 * side, -13.0)
		var knee := Vector2(3.0 * side + off * 0.45, -7.5 - absf(off) * 0.12)
		var ank := Vector2(3.0 * side + off, -4.0)
		var lc := pants if side < 0.0 else pants.lightened(0.12)
		oline(ci, hip, knee, lc, 5.0)
		oline(ci, knee, ank, lc, 4.6)
		orect(ci, Rect2(knee.x - 2.4, knee.y - 2.0, 4.8, 4.0), metal)
		# botte : tige haute, semelle-tuyère
		orect(ci, Rect2(ank.x - 3.8, -8.0, 8.4, 8.0), boot)
		ci.draw_rect(Rect2(ank.x - 3.8, -8.0, 8.4, 1.6), metal)
		orect(ci, Rect2(ank.x - 4.4, -1.8, 9.6, 2.4), Color("#2f333b") * m)
		ci.draw_rect(Rect2(ank.x - 2.6, -5.2, 5.4, 1.1), acc.lightened(0.25))
		if jet:
			var f := randf_range(8.0, 16.0)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(ank.x - 3.4, 0.6), Vector2(ank.x + 3.8, 0.6), Vector2(ank.x + 0.2, 0.6 + f)]), Color(1.0, 0.5, 0.1, 0.95))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(ank.x - 1.9, 0.6), Vector2(ank.x + 2.3, 0.6), Vector2(ank.x + 0.2, 0.6 + f * 0.6)]), Color(0.7, 0.9, 1.0, 0.95))
	# torse : gilet porte-plaques
	orect(ci, Rect2(-8, -31, 16, 20), vest)
	orect(ci, Rect2(-6, -29, 12, 12), body)
	ci.draw_rect(Rect2(-6, -29, 3, 12), Color(1, 1, 1, 0.12 * alpha))
	ci.draw_line(Vector2(-6, -17), Vector2(6, -17), Color(0, 0, 0, 0.35 * alpha), 1.0)
	ci.draw_line(Vector2(-4, -31), Vector2(-3, -15), acc, 1.6)
	ci.draw_line(Vector2(4, -31), Vector2(3, -15), acc, 1.6)
	orect(ci, Rect2(-8, -14.5, 16, 4), Color("#23262c") * m)
	orect(ci, Rect2(-1.5, -14, 3, 3), metal)
	orect(ci, Rect2(3, -14, 4, 5), vest.darkened(0.25))
	orect(ci, Rect2(-7, -14, 4, 5), vest.darkened(0.25))
	oline(ci, Vector2(-7, -30), Vector2(7, -14), Color("#2c2418") * m, 2.4)
	for k in 4:
		var bp := Vector2(-5.0 + k * 3.4, -28.0 + k * 3.8)
		ci.draw_rect(Rect2(bp.x - 0.8, bp.y - 1.4, 1.8, 3.0), Color("#b89850") * m)
	var pad := body.lightened(0.05)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-10, -33), Vector2(-2.5, -34), Vector2(-2, -26.5), Vector2(-10, -26)]), pad)
	ci.draw_polyline(PackedVector2Array([Vector2(-10, -33), Vector2(-2.5, -34), Vector2(-2, -26.5), Vector2(-10, -26), Vector2(-10, -33)]), OL, 1.4)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(10, -33), Vector2(2.5, -34), Vector2(2, -26.5), Vector2(10, -26)]), pad)
	ci.draw_polyline(PackedVector2Array([Vector2(10, -33), Vector2(2.5, -34), Vector2(2, -26.5), Vector2(10, -26), Vector2(10, -33)]), OL, 1.4)
	orect(ci, Rect2(5.5, -10.5, 2.4, 8), Color("#2a2d33") * m)
	# cou + tête (proportions réalistes)
	ci.draw_rect(Rect2(-3, -33, 6, 4), skin.darkened(0.25))
	ocirc(ci, Vector2(0, -36.5), 8.4, skin)
	ci.draw_arc(Vector2(0, -36.5), 6.4, 0.35, 2.8, 12, skin.darkened(0.18), 2.6)
	var la := Vector2(aim.x * facing, aim.y).normalized()
	ci.draw_rect(Rect2(1.8 + la.x * 0.8, -38.0 + la.y * 0.8, 4.6, 1.8), Color("#0d0e12") * m)
	ci.draw_rect(Rect2(-5.2 + la.x * 0.6, -38.0 + la.y * 0.6, 3.2, 1.6), Color("#0d0e12") * m)
	ci.draw_line(Vector2(-6.0, -40.6), Vector2(-0.5, -39.2), Color("#15151a") * m, 1.6)
	ci.draw_line(Vector2(1.5, -39.2), Vector2(7.5, -41.4), Color("#15151a") * m, 1.6)
	ci.draw_line(Vector2(1.5, -32.6), Vector2(5.5, -33.0), Color("#3a1f1f") * m, 1.2)
	hat(ci, str(s["hat"]), acc, body, m)
	# bras + arme
	var ang := aim.angle()
	ci.draw_set_transform(origin + Vector2(0, -25) * sc, ang, Vector2(sc, facing * sc))
	oline(ci, Vector2(0, 0), Vector2(5, 0), body.lightened(0.05), 5.0)
	ci.draw_set_transform(origin + Vector2(0, -25) * sc + Vector2.from_angle(ang) * 7.0 * sc, ang, Vector2(sc, facing * sc))
	weapon(ci, wkey, flash, m)
	ci.draw_set_transform(origin + Vector2(0, -25) * sc, ang, Vector2(sc, facing * sc))
	ocirc(ci, Vector2(7, 0.5), 3.0, Color("#22252b") * m)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
