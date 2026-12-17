class_name Proj
extends Node2D
## Projectiles : balles, roquettes, grenades, mines, mouton, etc.
## Seul le tireur ("mine") décide des impacts et explosions ; les autres pairs simulent le visuel.

var game
var id := 0
var owner_pid := 0
var key := ""
var w: Dictionary = {}
var t := ""
var vel := Vector2.ZERO
var mine := false
var age := 0.0
var fuse := 0.0
var gv := 0.0
var bnc := 0.0
var rest := false
var dead := false
var waiting := false
var armed := false
var flare_t := 1.2
var sdir := 1.0
var life := 8.0
var ccol := Color.WHITE
var home := false
var spin := 0.0
var hit_cd := 0.0
var trail_t := 0.0
var fire_t := 0.0
var owner_team := 0


func setup(g, opid: int, k: String, wd: Dictionary, p: Vector2, v: Vector2, pid_proj: int) -> void:
	game = g
	owner_pid = opid
	key = k
	w = wd
	position = p
	vel = v
	id = pid_proj
	t = str(w["t"])
	fuse = float(w.get("fuse", 0.0))
	bnc = float(w.get("bnc", 0.0))
	var defg := 0.0
	if t in ["grenade", "cluster", "dyn", "mine", "flare", "sheep", "fire"]:
		defg = 1.0
	gv = float(w.get("grav", defg))
	life = float(w.get("life", 8.0 + fuse))
	if t == "mine":
		life = 300.0
	if t == "flare":
		life = 30.0
	home = bool(w.get("home", false))
	ccol = Defs.col(str(w.get("col", "#ffffff")))
	var o = game.players.get(opid)
	mine = o != null and o.mine
	owner_team = o.team if o != null else 0
	if t == "sheep":
		sdir = 1.0 if v.x >= 0.0 else -1.0
	if t in ["bullet", "rocket", "plasma", "drill"]:
		rotation = vel.angle()


func finish() -> void:
	if dead:
		return
	dead = true
	game.projs.erase(id)
	queue_free()


func _physics_process(dt: float) -> void:
	if dead or game.state == "load":
		return
	age += dt
	hit_cd -= dt
	match t:
		"bullet", "rocket", "flame", "plasma", "drill":
			step_ballistic(dt)
		"grenade", "cluster", "flare", "dyn", "mine", "fire":
			step_grenade(dt)
		"sheep":
			step_sheep(dt)
	if dead:
		return
	if position.y > game.terrain.water_y + 20.0 or position.y > Defs.WORLD_H + 300.0:
		if mine and (t == "rocket" or t == "plasma"):
			game.bcast("r_rm", [id, position])
		else:
			finish()
		return
	if age > life:
		if mine and (t == "rocket" or t == "plasma"):
			game.explode_proj(self)
		else:
			finish()
		return
	if age > life + 1.5:
		finish()
		return
	queue_redraw()


func check_players():
	for p in game.players.values():
		if not p.alive:
			continue
		if p.pid == owner_pid and (age < 0.3 or t == "bullet"):
			continue
		if owner_team > 0 and p.team == owner_team and p.pid != owner_pid:
			continue
		if p.hit_test(position):
			return p
	return null


# ------------------------------------------------------------------ balistique
func step_ballistic(dt: float) -> void:
	if waiting:
		return
	vel.y += Defs.GRAVITY * gv * dt
	if home and age > 0.35:
		var tg = game.nearest_enemy_to(position, owner_pid)
		if tg != null:
			var want: Vector2 = tg.center() - position
			var ang := vel.angle_to(want)
			var mx := 2.4 * dt
			vel = vel.rotated(clampf(ang, -mx, mx))
			vel = vel.normalized() * minf(vel.length() + 120.0 * dt, 620.0)
	var mv := vel * dt
	var n := maxi(1, int(ceil(mv.length() / 5.0)))
	var sv := mv / float(n)
	for i in n:
		position += sv
		if t == "drill":
			game.terrain.carve(position, float(w.get("cr", 16)))
			if mine and hit_cd <= 0.0:
				var dp = check_players()
				if dp != null:
					hit_cd = 0.25
					game.to(dp.auth_peer, "r_damage", [dp.pid, float(w["dmg"]), owner_pid, vel.normalized() * 100.0])
			continue
		if game.terrain.is_solid(position):
			hit_terrain()
			return
		if mine:
			var p = check_players()
			if p != null:
				hit_player(p)
				return
	if key == "shuriken":
		rotation = age * 25.0
	elif t == "bullet" or t == "rocket" or t == "plasma" or t == "drill":
		rotation = vel.angle()
	trail_t -= dt
	if trail_t <= 0.0:
		if t == "rocket":
			trail_t = 0.03
			game.fx.smoke(position - vel.normalized() * 10.0)
		elif t == "plasma":
			trail_t = 0.04
			game.fx.add(position, Vector2.ZERO, 0.25, ccol, 4.0)
		elif t == "flame":
			trail_t = 0.03
			game.fx.add(position, Vector2(randf_range(-20, 20), randf_range(-30, 0)), 0.35, Color(1, randf_range(0.3, 0.7), 0.1, 0.8), 6.0, -40.0)


func hit_player(p) -> void:
	if t == "rocket" or t == "plasma":
		game.explode_proj(self)
		return
	var dmg := float(w["dmg"])
	var kb := float(w.get("kb", 60.0))
	var head := false
	if t == "bullet" and position.y < p.position.y - Player.BH * 0.72:
		dmg *= 1.5
		head = true
	game.to(p.auth_peer, "r_damage", [p.pid, dmg, owner_pid, vel.normalized() * kb])
	game.popup(p.center() + Vector2(0, -20), str(int(dmg)) + ("!" if head else ""), Color(1, 0.9, 0.3) if not head else Color(1, 0.4, 0.2))
	Sfx.play("hit", -8.0, 1.2)
	game.hit_mark(owner_pid)
	game.bcast("r_rm", [id, position])


func hit_terrain() -> void:
	match t:
		"rocket":
			if mine:
				game.explode_proj(self)
			else:
				waiting = true
				visible = false
		"plasma":
			var nrm: Vector2 = game.terrain.normal_at(position)
			position -= vel.normalized() * 6.0
			vel = vel.bounce(nrm) * bnc
			game.fx.sparks(position, nrm)
		"flame":
			game.fx.add(position, Vector2.ZERO, 0.3, Color(1, 0.5, 0.1, 0.8), 6.0, 0.0, 1)
			finish()
		_:
			game.fx.sparks(position, vel.normalized())
			var cr := int(w.get("cr", 0))
			if mine and cr > 0:
				game.bcast("r_explode", [position, float(cr), 0.0, 0.0, owner_pid, id])
			else:
				finish()


# ------------------------------------------------------------------ grenades & co
func step_grenade(dt: float) -> void:
	if waiting:
		return
	var impact := bool(w.get("impact", false))
	if not rest:
		vel.y += Defs.GRAVITY * gv * dt
		var mv := vel * dt
		var n := maxi(1, int(ceil(mv.length() / 4.0)))
		var sv := mv / float(n)
		for i in n:
			var np := position + sv
			if game.terrain.is_solid(np):
				if impact:
					if mine:
						game.explode_proj(self)
					else:
						waiting = true
						visible = false
					return
				var nrm: Vector2 = game.terrain.normal_at(np)
				var spd := vel.length()
				vel = vel.bounce(nrm) * bnc
				if spd > 160.0 and bnc > 0.0:
					Sfx.play("bounce", -10.0)
				if vel.length() < 40.0 or bnc == 0.0:
					vel = Vector2.ZERO
					rest = true
				break
			position = np
		spin += vel.x * dt * 0.05
	elif not game.terrain.is_solid(position + Vector2(0, 3)):
		rest = false
	match t:
		"mine":
			if rest and age > 1.0:
				armed = true
			if armed and mine:
				for p in game.players.values():
					if p.alive and p.center().distance_to(position) < 38.0 and (p.pid != owner_pid or age > 4.0):
						game.explode_proj(self)
						return
		"flare":
			if rest:
				flare_t -= dt
				if flare_t <= 0.0 and mine:
					game.explode_proj(self)
		"fire":
			fire_t -= dt
			if int(age * 30.0) % 3 == 0:
				game.fx.add(position + Vector2(randf_range(-8, 8), -3), Vector2(randf_range(-15, 15), randf_range(-90, -40)), 0.45, Color(1, randf_range(0.35, 0.8), 0.1, 0.85), randf_range(4.0, 7.0), -60.0)
			if fire_t <= 0.0 and mine:
				fire_t = 0.3
				for p in game.players.values():
					if p.alive and p.center().distance_to(position) < 28.0:
						game.to(p.auth_peer, "r_damage", [p.pid, float(w["dmg"]), owner_pid, Vector2(0, -50)])
		_:
			fuse -= dt
			if mine and bool(w.get("prox", false)) and age > 0.5:
				for p in game.players.values():
					if p.alive and p.pid != owner_pid and p.center().distance_to(position) < 34.0:
						game.explode_proj(self)
						return
			if fuse <= 0.0 and mine:
				game.explode_proj(self)
	trail_t -= dt
	if trail_t <= 0.0 and (t == "dyn" or t == "flare" or (fuse < 1.0 and t != "mine")):
		trail_t = 0.06
		game.fx.add(position + Vector2(0, -6), Vector2(randf_range(-20, 20), randf_range(-60, -20)), 0.3, Color(1, 0.8, 0.3), 2.5, 100.0)


func step_sheep(dt: float) -> void:
	fuse -= dt
	var terr: Terrain = game.terrain
	if terr.is_solid(position + Vector2(0, 1)):
		vel.y = 0.0
	else:
		vel.y = minf(vel.y + Defs.GRAVITY * dt, 800.0)
		position.y += vel.y * dt
		for k in 6:
			if terr.is_solid(position):
				position.y -= 1.0
	var nx := position.x + sdir * 90.0 * dt
	if terr.is_solid(Vector2(nx, position.y - 1.0)):
		var ok := false
		for up in range(1, 14):
			if not terr.is_solid(Vector2(nx, position.y - 1.0 - up)):
				position = Vector2(nx, position.y - up)
				ok = true
				break
		if not ok:
			sdir = -sdir
	else:
		position.x = nx
	if mine:
		if fuse <= 0.0:
			game.explode_proj(self)
			return
		for p in game.players.values():
			if p.alive and p.pid != owner_pid and p.center().distance_to(position) < 40.0:
				game.explode_proj(self)
				return


# ------------------------------------------------------------------ dessin
func _draw() -> void:
	match t:
		"bullet":
			if key == "shuriken":
				var st := PackedVector2Array()
				for k in 8:
					st.append(Vector2.from_angle(TAU * float(k) / 8.0) * (8.0 if k % 2 == 0 else 2.6))
				draw_colored_polygon(st, Color("#c8d0dc"))
				draw_circle(Vector2.ZERO, 1.4, Color("#22262d"))
			elif key == "nail":
				draw_line(Vector2(-5, 0), Vector2(2, 0), Color("#cfd3da"), 1.6)
			elif key == "crossbow":
				draw_line(Vector2(-14, 0), Vector2(4, 0), Color("#a0703a"), 3.0)
				draw_colored_polygon(PackedVector2Array([Vector2(4, -3), Vector2(10, 0), Vector2(4, 3)]), Color("#dddddd"))
			else:
				var tl := 34.0 if key == "sniper" else 16.0
				var hc := Color(1.0, 0.85, 0.45) if key != "sniper" else Color(0.6, 0.85, 1.0)
				draw_line(Vector2(-tl, 0), Vector2.ZERO, Color(hc.r, hc.g, hc.b, 0.25), 6.0)
				draw_line(Vector2(-tl * 0.6, 0), Vector2.ZERO, Color(hc.r, hc.g, hc.b, 0.7), 3.0)
				draw_line(Vector2(-tl * 0.3, 0), Vector2(2, 0), Color.WHITE, 1.8)
		"rocket":
			draw_rect(Rect2(-10, -3, 18, 6), ccol)
			draw_colored_polygon(PackedVector2Array([Vector2(8, -3), Vector2(14, 0), Vector2(8, 3)]), Color("#cc3333"))
			draw_colored_polygon(PackedVector2Array([Vector2(-10, -3), Vector2(-14, -7), Vector2(-6, -3)]), Color("#444444"))
			draw_colored_polygon(PackedVector2Array([Vector2(-10, 3), Vector2(-14, 7), Vector2(-6, 3)]), Color("#444444"))
			draw_colored_polygon(PackedVector2Array([Vector2(-10, -2), Vector2(-20 - randf() * 6.0, 0), Vector2(-10, 2)]), Color(1, 0.7, 0.2, 0.9))
		"fire":
			var fl := 0.7 + 0.3 * sin(age * 30.0)
			draw_colored_polygon(PackedVector2Array([Vector2(-8, 2), Vector2(-4, -12 * fl), Vector2(0, -4), Vector2(4, -16 * fl), Vector2(8, 2)]), Color(1.0, 0.45, 0.1, 0.85))
			draw_colored_polygon(PackedVector2Array([Vector2(-4, 2), Vector2(0, -9 * fl), Vector2(4, 2)]), Color(1.0, 0.9, 0.4, 0.9))
		"grenade", "cluster":
			rotation = spin
			if key == "banana" or key == "banana2":
				draw_arc(Vector2.ZERO, 7.0, 0.3, 2.6, 8, Color("#ffd83a"), 4.0)
			elif key == "molotov":
				draw_rect(Rect2(-4, -2, 8, 9), Color(0.3, 0.6, 0.3, 0.9))
				draw_rect(Rect2(-2, -7, 4, 5), Color(0.3, 0.6, 0.3, 0.9))
				draw_colored_polygon(PackedVector2Array([Vector2(-2, -7), Vector2(0, -13 - randf() * 3.0), Vector2(2, -7)]), Color(1.0, 0.6, 0.1, 0.95))
			elif key == "nailbomb":
				draw_circle(Vector2.ZERO, 5.5, Color("#555a63"))
				for k in 8:
					var a := TAU * float(k) / 8.0
					draw_line(Vector2.from_angle(a) * 5.0, Vector2.from_angle(a) * 8.0, Color("#cfd3da"), 1.4)
			elif key == "sticky":
				draw_circle(Vector2.ZERO, 6.0, Color("#e8c13a"))
				draw_circle(Vector2(-2, -2), 2.0, Color("#fff2a0"))
				draw_circle(Vector2(3, 3), 2.4, Color("#c8a020"))
				draw_circle(Vector2(0, 0), 1.6, Color("#ff3a2a") if int(age * 6.0) % 2 == 0 else Color("#551111"))
			else:
				var r := 5.5 if key != "holy" else 7.0
				draw_circle(Vector2.ZERO, r, ccol)
				draw_circle(Vector2(-1.5, -1.5), r * 0.35, ccol.lightened(0.5))
				draw_line(Vector2(0, -r), Vector2(3, -r - 3), Color("#cccccc"), 1.5)
				if key == "holy":
					draw_rect(Rect2(-1, -5, 2, 10), Color.WHITE)
					draw_rect(Rect2(-4, -2, 8, 2), Color.WHITE)
		"dyn":
			draw_rect(Rect2(-3, -8, 6, 16), Color("#d03030"))
			draw_rect(Rect2(-3, -3, 6, 2), Color("#ffffff"))
			draw_line(Vector2(0, -8), Vector2(2, -12), Color("#ffcc33"), 1.5)
		"mine":
			draw_circle(Vector2.ZERO, 7.0, Color("#6a6a6a"))
			draw_rect(Rect2(-9, 2, 18, 5), Color("#4a4a4a"))
			var on := armed and int(age * 4.0) % 2 == 0
			draw_circle(Vector2(0, -3), 2.2, Color("#ff2222") if on else Color("#551111"))
		"flame":
			var a := clampf(1.0 - age / life, 0.0, 1.0)
			draw_circle(Vector2.ZERO, 4.0 + age * 12.0, Color(1.0, 0.4 + 0.5 * (1.0 - a), 0.1, 0.5 * a + 0.15))
		"plasma":
			draw_circle(Vector2.ZERO, 11.0, Color(ccol.r, ccol.g, ccol.b, 0.25))
			draw_circle(Vector2.ZERO, 7.0, Color(ccol.r, ccol.g, ccol.b, 0.7))
			draw_circle(Vector2.ZERO, 3.5, Color.WHITE)
		"drill":
			draw_colored_polygon(PackedVector2Array([Vector2(-10, -7), Vector2(14, 0), Vector2(-10, 7)]), Color("#9aa0aa"))
			draw_line(Vector2(-4, -4), Vector2(8, 0), Color("#555a66"), 2.0)
		"sheep":
			var blink := fuse < 1.5 and int(age * 8.0) % 2 == 0
			var wc := Color("#ffb0b0") if blink else Color("#f4f4f4")
			var s := sdir
			for o in [Vector2(-6, -8), Vector2(0, -11), Vector2(6, -8), Vector2(-3, -5), Vector2(4, -5)]:
				draw_circle(Vector2(o.x, o.y), 6.0, wc)
			draw_circle(Vector2(10.0 * s, -9), 4.0, Color("#333333"))
			var lg := sin(age * 20.0) * 2.0
			draw_line(Vector2(-4, -3), Vector2(-4 + lg, 0), Color("#333333"), 2.0)
			draw_line(Vector2(4, -3), Vector2(4 - lg, 0), Color("#333333"), 2.0)
		"flare":
			rotation = spin
			draw_circle(Vector2.ZERO, 5.0, Color("#ff8a2a"))
			draw_circle(Vector2.ZERO, 8.0 + sin(age * 20.0), Color(1, 0.5, 0.1, 0.25))
