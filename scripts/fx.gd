class_name Fx
extends Node2D
## Particules, anneaux, rayons, textes flottants, eau.

var pp := PackedVector2Array()
var pv := PackedVector2Array()
var pl := PackedFloat32Array()
var pm := PackedFloat32Array()
var pc := PackedColorArray()
var ps := PackedFloat32Array()
var pg := PackedFloat32Array()
var pk := PackedInt32Array()
var rings: Array = []
var beams: Array = []
var texts: Array = []
var water_y := INF
var lava := false
var terrain: Terrain = null
var gib_list: Array = []
var time := 0.0
const MAXP := 700


func add(p: Vector2, v: Vector2, life: float, col: Color, size: float, grav: float = 0.0, kind: int = 0) -> void:
	if pp.size() >= MAXP:
		return
	pp.append(p)
	pv.append(v)
	pl.append(life)
	pm.append(life)
	pc.append(col)
	ps.append(size)
	pg.append(grav)
	pk.append(kind)


func _kill(i: int) -> void:
	var last := pp.size() - 1
	pp[i] = pp[last]
	pv[i] = pv[last]
	pl[i] = pl[last]
	pm[i] = pm[last]
	pc[i] = pc[last]
	ps[i] = ps[last]
	pg[i] = pg[last]
	pk[i] = pk[last]
	pp.resize(last)
	pv.resize(last)
	pl.resize(last)
	pm.resize(last)
	pc.resize(last)
	ps.resize(last)
	pg.resize(last)
	pk.resize(last)


func _process(dt: float) -> void:
	time += dt
	var i := 0
	while i < pp.size():
		pl[i] -= dt
		if pl[i] <= 0.0:
			_kill(i)
			continue
		var v := pv[i]
		v.y += pg[i] * dt
		if pk[i] == 1:
			v *= (1.0 - 1.5 * dt)
		pv[i] = v
		pp[i] += v * dt
		i += 1
	var j := 0
	while j < rings.size():
		rings[j][1] += dt * 3.0
		if rings[j][1] >= 1.0:
			rings.remove_at(j)
		else:
			j += 1
	j = 0
	while j < beams.size():
		beams[j][3] -= dt
		if beams[j][3] <= 0.0:
			beams.remove_at(j)
		else:
			j += 1
	j = 0
	while j < texts.size():
		texts[j][2] += dt
		texts[j][0] += Vector2(0, -42.0 * dt)
		if texts[j][2] > 0.9:
			texts.remove_at(j)
		else:
			j += 1
	var gi := 0
	while gi < gib_list.size():
		var g: Array = gib_list[gi]
		g[6] = float(g[6]) - dt
		if float(g[6]) <= 0.0:
			gib_list.remove_at(gi)
			continue
		var v: Vector2 = g[1]
		v.y += 900.0 * dt
		var np: Vector2 = g[0] + v * dt
		if terrain != null and terrain.is_solid(np):
			v = Vector2(v.x * 0.7, -v.y * 0.35)
			if absf(v.y) < 40.0:
				v.y = 0.0
			if absf(v.x) < 15.0:
				v.x = 0.0
			g[3] = float(g[3]) * 0.6
			np = g[0]
			if randf() < 0.4:
				add(np, Vector2(randf_range(-30, 30), randf_range(-40, 0)), 0.3, Color(0.7, 0.05, 0.08), 2.5, 400.0)
		else:
			g[2] = float(g[2]) + float(g[3]) * dt
			if v.length() > 220.0 and randf() < 0.35:
				add(np, Vector2.ZERO, 0.35, Color(0.7, 0.05, 0.08), 2.2, 300.0)
		g[1] = v
		g[0] = np
		gi += 1
	queue_redraw()


func _draw() -> void:
	for g in gib_list:
		var ga := clampf(float(g[6]), 0.0, 1.0)
		var gc: Color = g[4]
		gc.a = ga
		var gp: Vector2 = g[0]
		var sz: float = g[5]
		match int(g[7]):
			0:
				draw_circle(gp, sz + 1.5, Color(0.04, 0.04, 0.06, ga))
				draw_circle(gp, sz, gc)
				draw_circle(gp + Vector2.from_angle(float(g[2])) * 2.0, 1.4, Color(0, 0, 0, ga))
			1:
				draw_set_transform(gp, float(g[2]), Vector2.ONE)
				draw_rect(Rect2(-sz, -sz * 0.7, sz * 2.0, sz * 1.4), Color(0.04, 0.04, 0.06, ga))
				draw_rect(Rect2(-sz + 1.2, -sz * 0.7 + 1.2, sz * 2.0 - 2.4, sz * 1.4 - 2.4), gc)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_:
				var e := gp + Vector2.from_angle(float(g[2])) * sz * 1.6
				draw_line(gp, e, Color(0.04, 0.04, 0.06, ga), 5.0)
				draw_line(gp, e, gc, 3.0)
	for i in pp.size():
		var a := pl[i] / pm[i]
		var c := pc[i]
		if pk[i] == 1:
			c.a *= a * 0.6
			draw_circle(pp[i], ps[i] * (1.6 - a), c)
		else:
			c.a *= clampf(a * 1.6, 0.0, 1.0)
			draw_circle(pp[i], ps[i] * (0.4 + a * 0.6), c)
	for r in rings:
		var t: float = r[1]
		var col: Color = r[3]
		col.a = 1.0 - t
		draw_arc(r[0], float(r[2]) * t, 0.0, TAU, 36, col, 5.0 * (1.0 - t) + 1.0)
	for b in beams:
		var col2: Color = b[2]
		var al: float = clampf(float(b[3]) / 0.12, 0.0, 1.0)
		col2.a = 0.35 * al
		draw_line(b[0], b[1], col2, 9.0)
		draw_line(b[0], b[1], Color(1, 1, 1, al), 2.0)
	var font := ThemeDB.fallback_font
	for tx in texts:
		var c2: Color = tx[3]
		c2.a = 1.0 - float(tx[2]) / 0.9
		draw_string(font, tx[0] + Vector2(1, 1), str(tx[1]), HORIZONTAL_ALIGNMENT_CENTER, 80.0, 18, Color(0, 0, 0, c2.a))
		draw_string(font, tx[0] - Vector2(40, 0), str(tx[1]), HORIZONTAL_ALIGNMENT_CENTER, 80.0, 18, c2)
	if is_finite(water_y):
		var pts := PackedVector2Array()
		var x := 0.0
		while x <= Defs.WORLD_W + 40.0:
			pts.append(Vector2(x, water_y + sin(x * 0.02 + time * 2.0) * 5.0))
			x += 40.0
		var top := PackedVector2Array(pts)
		pts.append(Vector2(Defs.WORLD_W + 40.0, water_y + 600.0))
		pts.append(Vector2(0, water_y + 600.0))
		if lava:
			draw_colored_polygon(pts, Color(0.95, 0.28, 0.04, 0.9))
			draw_polyline(top, Color(1.0, 0.85, 0.3, 1.0), 4.0)
			for k in 14:
				var bx := fposmod(float(k) * 233.0 + time * 20.0, Defs.WORLD_W)
				draw_circle(Vector2(bx, water_y + 10.0 + 8.0 * sin(time * 3.0 + k)), 5.0 + 3.0 * sin(time * 2.0 + k * 2.0), Color(1.0, 0.7, 0.2, 0.7))
		else:
			draw_colored_polygon(pts, Color(0.1, 0.35, 0.7, 0.62))
			draw_polyline(top, Color(0.7, 0.9, 1.0, 0.8), 3.0)


func explosion(p: Vector2, r: float) -> void:
	rings.append([p, 0.0, r * 1.3, Color(1, 0.9, 0.5)])
	add(p, Vector2.ZERO, 0.22, Color(1, 1, 0.85), r * 0.7)
	var n := int(clampf(r * 0.6, 10.0, 60.0))
	for i in n:
		var s := randf_range(0.2, 1.0) * r * 4.0
		add(p, Vector2.from_angle(randf() * TAU) * s, randf_range(0.3, 0.8), Color(1, randf_range(0.3, 0.8), 0.1), randf_range(3.0, 7.0), 300.0)
	for i in int(n * 0.5):
		add(p + Vector2(randf_range(-r, r), randf_range(-r, r)) * 0.3, Vector2(randf_range(-30, 30), randf_range(-60, -10)), randf_range(0.8, 1.6), Color(0.25, 0.25, 0.25), 9.0, -20.0, 1)
	for i in int(n * 0.6):
		add(p, Vector2.from_angle(randf() * TAU) * randf_range(60.0, r * 3.0), randf_range(0.6, 1.2), Color(0.45, 0.3, 0.18), randf_range(2.0, 4.0), 700.0)


func burst(p: Vector2, col: Color, n: int, speed: float) -> void:
	for i in n:
		add(p, Vector2.from_angle(randf() * TAU) * randf_range(0.2, 1.0) * speed, randf_range(0.3, 0.7), col, randf_range(2.0, 4.0), 200.0)


func sparks(p: Vector2, dir: Vector2) -> void:
	for i in 5:
		add(p, (-dir + Vector2(randf_range(-0.7, 0.7), randf_range(-0.7, 0.7))).normalized() * randf_range(60.0, 220.0), randf_range(0.15, 0.35), Color(1, 0.85, 0.4), 2.0, 300.0)


func blood(p: Vector2) -> void:
	for i in 8:
		add(p, Vector2.from_angle(randf() * TAU) * randf_range(40.0, 180.0), randf_range(0.3, 0.6), Color(0.8, 0.1, 0.1), randf_range(2.0, 3.5), 500.0)


func dust(p: Vector2, n: int = 5) -> void:
	for i in n:
		add(p + Vector2(randf_range(-6, 6), 0), Vector2(randf_range(-50, 50), randf_range(-40, -5)), 0.4, Color(0.75, 0.7, 0.62, 0.6), 4.0, 0.0, 1)


func gibs(p: Vector2, col: Color, skin: Color = Color("#f1c9a0")) -> void:
	var parts := [[0, skin, 6.0], [1, col, 5.0], [1, col.darkened(0.3), 4.0], [2, col.darkened(0.4), 4.0], [2, col.darkened(0.4), 4.0], [2, skin, 3.0]]
	for pt in parts:
		gib_list.append([p + Vector2(randf_range(-4, 4), randf_range(-10, 4)), Vector2.from_angle(randf() * TAU) * randf_range(80.0, 320.0) + Vector2(0, -160), randf() * TAU, randf_range(-10.0, 10.0), pt[1], pt[2], 8.0, pt[0]])
	for i in 22:
		var c := col if i % 2 == 0 else Color(0.8, 0.1, 0.15)
		add(p, Vector2.from_angle(randf() * TAU) * randf_range(60.0, 360.0) + Vector2(0, -120), randf_range(0.8, 1.6), c, randf_range(3.0, 6.0), 700.0)
	explosion(p, 24.0)


func muzzle(p: Vector2, dir: Vector2) -> void:
	for i in 3:
		add(p, (dir + Vector2(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3))) * randf_range(80.0, 200.0), 0.12, Color(1, 0.9, 0.5), 3.0)


func smoke(p: Vector2, col: Color = Color(0.7, 0.7, 0.7)) -> void:
	add(p, Vector2(randf_range(-10, 10), randf_range(-10, 10)), 0.7, col, 4.0, -10.0, 1)


func popup(p: Vector2, s: String, col: Color) -> void:
	texts.append([p, s, 0.0, col])


func beam(a: Vector2, b: Vector2, col: Color) -> void:
	beams.append([a, b, col, 0.12])
