class_name Backdrop
extends Node2D
## Décor peint façon Mini Militia : ciel, nuages, montagnes, silhouettes (arbres, bâtiments...) en parallaxe.

var cam: Camera2D
var map_type := 0     # index de thème (voir Defs.MAPS)
var t := 0.0
var stars := PackedVector2Array()


func _ready() -> void:
	for i in 110:
		stars.append(Vector2(randf(), randf() * 0.75))


func _process(dt: float) -> void:
	t += dt
	queue_redraw()


func _pal() -> Dictionary:
	match map_type:
		1:
			return {"top": Color("#5f82a6"), "bot": Color("#d6e0e8"), "m": [Color("#b4c4d2"), Color("#94a8bc"), Color("#788ea6")], "sun": Color("#f4f0dc"), "stars": false, "deco": "pine", "dcol": Color("#2e4a54"), "cloud": 0.4}
		2:
			return {"top": Color("#0a0714"), "bot": Color("#2a1c3c"), "m": [Color("#34244e"), Color("#281c40"), Color("#1c1430")], "sun": Color("#8affe0"), "stars": true, "deco": "crystal", "dcol": Color("#3a9a8a"), "cloud": 0.0}
		3:
			return {"top": Color("#5a4050"), "bot": Color("#d09a64"), "m": [Color("#b27650"), Color("#945a44"), Color("#744438")], "sun": Color("#f6e2a0"), "stars": false, "deco": "cactus", "dcol": Color("#5a3a30"), "cloud": 0.2}
		4:
			return {"top": Color("#080e16"), "bot": Color("#22384a"), "m": [Color("#20384e"), Color("#182c40"), Color("#101e30")], "sun": Color("#bcd8f0"), "stars": true, "deco": "building", "dcol": Color("#0e1a28"), "cloud": 0.05}
		5:
			return {"top": Color("#02030a"), "bot": Color("#10142e"), "m": [Color("#363950"), Color("#292b40"), Color("#1c1e30")], "sun": Color("#3e78c8"), "stars": true, "deco": "rock", "dcol": Color("#202236"), "cloud": 0.0}
		6:
			return {"top": Color("#34687a"), "bot": Color("#98b088"), "m": [Color("#5e7e5e"), Color("#436044"), Color("#2a4430")], "sun": Color("#eee4a0"), "stars": false, "deco": "tree", "dcol": Color("#16341c"), "cloud": 0.5}
		7:
			return {"top": Color("#16101c"), "bot": Color("#7a4034"), "m": [Color("#503646"), Color("#3c2a38"), Color("#281c28")], "sun": Color("#e8a468"), "stars": false, "deco": "castle", "dcol": Color("#1e1420"), "cloud": 0.15}
		8:
			return {"top": Color("#100404"), "bot": Color("#7a2408"), "m": [Color("#42160e"), Color("#30100a"), Color("#200a06")], "sun": Color("#ff7a2a"), "stars": false, "deco": "spire", "dcol": Color("#160604"), "cloud": 0.0}
		_:
			return {"top": Color("#37648c"), "bot": Color("#b2c6d2"), "m": [Color("#84989f"), Color("#64808a"), Color("#445e66")], "sun": Color("#ece2bc"), "stars": false, "deco": "tree", "dcol": Color("#25432c"), "cloud": 0.7}


func _h(i: int) -> float:
	return fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)


func _ridge(li: int, wx: float, vp: Vector2) -> float:
	var base_y := vp.y * (0.6 + 0.1 * float(li))
	var amp := 70.0 - 16.0 * float(li)
	return base_y + sin(wx * 0.004 * (li + 1)) * amp + sin(wx * 0.011 + li) * amp * 0.4


func _deco(kind: String, sx: float, y: float, sc: float, col: Color, h: float) -> void:
	var dk := col.darkened(0.35)
	match kind:
		"tree":
			draw_rect(Rect2(sx - 3.0 * sc, y - 24.0 * sc, 6.0 * sc, 26.0 * sc), dk)
			draw_circle(Vector2(sx, y - 36.0 * sc), 17.0 * sc, col)
			draw_circle(Vector2(sx - 11.0 * sc, y - 26.0 * sc), 12.0 * sc, col)
			draw_circle(Vector2(sx + 11.0 * sc, y - 26.0 * sc), 12.0 * sc, col)
		"pine":
			draw_rect(Rect2(sx - 2.5 * sc, y - 10.0 * sc, 5.0 * sc, 12.0 * sc), dk)
			for k in 3:
				var w := (24.0 - k * 5.0) * sc
				var ty := y - (10.0 + k * 15.0) * sc
				draw_colored_polygon(PackedVector2Array([Vector2(sx - w, ty), Vector2(sx + w, ty), Vector2(sx, ty - 24.0 * sc)]), col)
				draw_colored_polygon(PackedVector2Array([Vector2(sx - w * 0.45, ty - 11.0 * sc), Vector2(sx + w * 0.45, ty - 11.0 * sc), Vector2(sx, ty - 24.0 * sc)]), Color(1, 1, 1, 0.8))
		"cactus":
			var hh := (40.0 + 30.0 * h) * sc
			draw_rect(Rect2(sx - 5.0 * sc, y - hh, 10.0 * sc, hh + 2.0), col)
			draw_circle(Vector2(sx, y - hh), 5.0 * sc, col)
			draw_rect(Rect2(sx - 17.0 * sc, y - hh * 0.65, 12.0 * sc, 5.0 * sc), col)
			draw_rect(Rect2(sx - 17.0 * sc, y - hh * 0.85, 5.0 * sc, hh * 0.25), col)
			draw_rect(Rect2(sx + 5.0 * sc, y - hh * 0.5, 12.0 * sc, 5.0 * sc), col)
			draw_rect(Rect2(sx + 12.0 * sc, y - hh * 0.7, 5.0 * sc, hh * 0.25), col)
		"building":
			var w2 := (46.0 + 70.0 * h) * sc
			var hh2 := (90.0 + 170.0 * _h(int(sx * 0.1) + 3)) * sc
			draw_rect(Rect2(sx - w2 * 0.5, y - hh2, w2, hh2 + 4.0), col)
			draw_rect(Rect2(sx - w2 * 0.5, y - hh2, w2, 4.0 * sc), col.lightened(0.15))
			var rows := int(hh2 / (18.0 * sc))
			var cols := int(w2 / (16.0 * sc))
			for r in rows:
				for c in cols:
					if _h(r * 31 + c * 7 + int(h * 100.0)) > 0.55:
						draw_rect(Rect2(sx - w2 * 0.5 + 5.0 * sc + c * 16.0 * sc, y - hh2 + 8.0 * sc + r * 18.0 * sc, 7.0 * sc, 9.0 * sc), Color(1.0, 0.9, 0.5, 0.75))
			if h > 0.6:
				draw_rect(Rect2(sx - 2.0 * sc, y - hh2 - 30.0 * sc, 4.0 * sc, 30.0 * sc), col)
				draw_circle(Vector2(sx, y - hh2 - 30.0 * sc), 3.0 * sc, Color(1, 0.3, 0.3, 0.6 + 0.4 * sin(t * 4.0)))
		"castle":
			var cw2 := (60.0 + 80.0 * h) * sc
			var ch2 := (90.0 + 80.0 * h) * sc
			draw_rect(Rect2(sx - cw2 * 0.5, y - ch2, cw2, ch2 + 4.0), col)
			for k in 4:
				draw_rect(Rect2(sx - cw2 * 0.5 + k * cw2 * 0.28, y - ch2 - 10.0 * sc, cw2 * 0.16, 10.0 * sc), col)
			draw_rect(Rect2(sx - 3.0 * sc, y - ch2 * 0.6, 6.0 * sc, 14.0 * sc), Color(1.0, 0.75, 0.3, 0.7))
			draw_rect(Rect2(sx - 1.0 * sc, y - ch2 - 34.0 * sc, 2.0 * sc, 24.0 * sc), col)
			draw_colored_polygon(PackedVector2Array([Vector2(sx + sc, y - ch2 - 34.0 * sc), Vector2(sx + 16.0 * sc, y - ch2 - 28.0 * sc), Vector2(sx + sc, y - ch2 - 22.0 * sc)]), Color("#a02a2a"))
		"spire":
			var hh4 := (60.0 + 120.0 * h) * sc
			draw_colored_polygon(PackedVector2Array([Vector2(sx - 20.0 * sc, y), Vector2(sx - 5.0 * sc, y - hh4), Vector2(sx + 4.0 * sc, y - hh4 * 0.8), Vector2(sx + 24.0 * sc, y)]), col)
			draw_line(Vector2(sx - 5.0 * sc, y - hh4), Vector2(sx - 1.0 * sc, y - hh4 * 0.3), Color(1.0, 0.4, 0.1, 0.55), 2.0)
		"crystal":
			var hh3 := (35.0 + 40.0 * h) * sc
			draw_circle(Vector2(sx, y - hh3 * 0.5), hh3 * 0.8, Color(col.r, col.g, col.b, 0.12))
			draw_colored_polygon(PackedVector2Array([Vector2(sx - 9.0 * sc, y), Vector2(sx - 6.0 * sc, y - hh3 * 0.7), Vector2(sx, y - hh3), Vector2(sx + 6.0 * sc, y - hh3 * 0.7), Vector2(sx + 9.0 * sc, y)]), col)
			draw_colored_polygon(PackedVector2Array([Vector2(sx, y - hh3), Vector2(sx + 6.0 * sc, y - hh3 * 0.7), Vector2(sx + 9.0 * sc, y), Vector2(sx, y)]), col.darkened(0.3))
		_:
			draw_colored_polygon(PackedVector2Array([Vector2(sx - 30.0 * sc, y), Vector2(sx - 18.0 * sc, y - 22.0 * sc * (0.5 + h)), Vector2(sx + 6.0 * sc, y - 30.0 * sc * (0.5 + h)), Vector2(sx + 28.0 * sc, y - 10.0 * sc), Vector2(sx + 34.0 * sc, y)]), col)


func _draw() -> void:
	var vp := get_viewport_rect().size
	var p := _pal()
	var top: Color = p["top"]
	var bot: Color = p["bot"]
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(vp.x, 0), vp, Vector2(0, vp.y)]), PackedColorArray([top, top, bot, bot]))
	if p["stars"]:
		for s in stars:
			var tw := 0.5 + 0.5 * sin(t * 2.0 + s.x * 40.0)
			draw_circle(Vector2(s.x * vp.x, s.y * vp.y), 1.0 + tw, Color(1, 1, 1, 0.45 + 0.4 * tw))
	var sc: Color = p["sun"]
	var sp := Vector2(vp.x * 0.78, vp.y * 0.22)
	if map_type == 5:
		draw_circle(sp, 74.0, Color(sc.r, sc.g, sc.b, 0.2))
		draw_circle(sp, 58.0, sc)
		draw_circle(sp + Vector2(-14, -8), 20.0, Color("#3fae5a"))
		draw_circle(sp + Vector2(18, 14), 14.0, Color("#3fae5a"))
		draw_circle(sp + Vector2(-34, -30), 10.0, Color(1, 1, 1, 0.5))
	else:
		draw_circle(sp, 90.0, Color(sc.r, sc.g, sc.b, 0.12))
		draw_circle(sp, 62.0, Color(sc.r, sc.g, sc.b, 0.25))
		draw_circle(sp, 40.0, sc)
	var cx := 0.0
	if cam != null:
		cx = cam.get_screen_center_position().x
	var ca: float = p["cloud"]
	if ca > 0.0:
		for i in 6:
			var x := fposmod(float(i) * 330.0 + t * (6.0 + i * 2.0) - cx * 0.04, vp.x + 400.0) - 200.0
			var y := vp.y * (0.12 + 0.07 * float(i % 3))
			var cc := Color(1, 1, 1, 0.85 * ca)
			var oc := Color(0.35, 0.5, 0.7, 0.35 * ca)
			for pass_i in 2:
				var rr := 1.0 if pass_i == 1 else 1.12
				var col := cc if pass_i == 1 else oc
				draw_circle(Vector2(x, y), 30.0 * rr, col)
				draw_circle(Vector2(x + 32, y + 6), 24.0 * rr, col)
				draw_circle(Vector2(x - 32, y + 8), 22.0 * rr, col)
				draw_circle(Vector2(x + 8, y - 14), 22.0 * rr, col)
	if map_type == 2:
		var cd: Color = p["dcol"]
		for i in range(-1, int(vp.x / 90.0) + 3):
			var wx := float(i) * 90.0
			var sx := wx - cx * 0.1
			var hh := 30.0 + 90.0 * _h(i + 40)
			var ww := 22.0 + 20.0 * _h(i + 9)
			draw_colored_polygon(PackedVector2Array([Vector2(sx - ww, 0), Vector2(sx + ww, 0), Vector2(sx, hh)]), Color("#1a1038"))
			draw_circle(Vector2(sx, hh), 3.0, Color(cd.r, cd.g, cd.b, 0.5 + 0.4 * sin(t * 2.0 + i)))
	if map_type == 8:
		for k in 36:
			var ex := fposmod(float(k) * 97.0 + sin(t + k) * 20.0, vp.x)
			var ey := fposmod(vp.y - float(k) * 41.0 - t * (30.0 + k), vp.y)
			draw_circle(Vector2(ex, ey), 1.5 + 0.8 * sin(t * 3.0 + k), Color(1.0, 0.6, 0.2, 0.7))
		var vx := vp.x * 0.3 - cx * 0.03
		draw_colored_polygon(PackedVector2Array([Vector2(vx - 260, vp.y), Vector2(vx - 40, vp.y * 0.42), Vector2(vx + 40, vp.y * 0.42), Vector2(vx + 260, vp.y)]), Color("#2a0c08"))
		draw_colored_polygon(PackedVector2Array([Vector2(vx - 40, vp.y * 0.42), Vector2(vx + 40, vp.y * 0.42), Vector2(vx + 12, vp.y * 0.46), Vector2(vx - 12, vp.y * 0.46)]), Color(1.0, 0.45, 0.1, 0.9))
		draw_circle(Vector2(vx, vp.y * 0.4), 60.0, Color(1.0, 0.4, 0.1, 0.15))
	var mcols: Array = p["m"]
	var kind: String = p["deco"]
	var dcol: Color = p["dcol"]
	for li in 3:
		var f := 0.06 + 0.07 * float(li)
		var pts := PackedVector2Array()
		var sx2 := 0.0
		while sx2 <= vp.x + 60.0:
			pts.append(Vector2(sx2, _ridge(li, sx2 + cx * f, vp)))
			sx2 += 50.0
		var edge := PackedVector2Array(pts)
		pts.append(Vector2(vp.x + 60.0, vp.y))
		pts.append(Vector2(0, vp.y))
		draw_colored_polygon(pts, mcols[li])
		draw_polyline(edge, Color(0, 0, 0, 0.18), 2.0)
		if li >= 1:
			var sp2 := 110.0 if li == 1 else 160.0
			var scl := 0.55 if li == 1 else 0.85
			var dc := dcol.lerp(mcols[li], 0.35 if li == 1 else 0.0)
			var i0 := int(floor(cx * f / sp2)) - 1
			for i in range(i0, i0 + int(vp.x / sp2) + 4):
				var hh2 := _h(i * 5 + li)
				if hh2 < 0.25:
					continue
				var wx2 := float(i) * sp2 + 40.0 * hh2
				_deco(kind, wx2 - cx * f, _ridge(li, wx2, vp) + 6.0, scl * (0.8 + 0.5 * hh2), dc, hh2)
