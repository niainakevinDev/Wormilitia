class_name Player
extends Node2D
## Un ver-soldat : physique custom (jetpack, corde), armes, IA des bots.

const HW := 10.0
const BH := 34.0
const OX := [-9.0, 0.0, 9.0]
const OY := [-1.0, -12.0, -23.0, -33.0]

var game
var terrain: Terrain
var pid := 0
var auth_peer := 1
var pname := "Ver"
var skin := 0
var mine := false
var is_bot := false
var alive := false
var hp := 100.0
var vel := Vector2.ZERO
var on_floor := false
var was_floor := false
var aim := Vector2.RIGHT
var facing := 1
var fuel := 100.0
var jet_on := false
var jet_cd := 0.0
var rope_on := false
var rope_anchor := Vector2.ZERO
var rope_len := 0.0
var slots: Array = []
var cur := 0
var cd := 0.0
var gcd := 0.0
var reload_t := 0.0
var latch := false
var gcount := {}
var gsel := 0
var kills := 0
var deaths := 0
var respawn_t := 0.0
var invuln := 0.0
var walk_t := 0.0
var flash := 0.0
var fire_flash := 0.0
var next_id := 0
var last_attacker := -1
var stuck_t := 0.0
var team := 0
var armor := 0.0
var gg_level := 0
var streak := 0
var multi_n := 0
var multi_t := 0.0
var coyote := 0.0
var dust_t := 0.0
var skill := 1
# entrées
var in_move := 0.0
var in_jump := false
var in_down := false
var in_aim := Vector2.ZERO
var in_fire := false
# marionnette réseau
var tgt_pos := Vector2.ZERO
var puppet_key := "pistol"
# IA
var ai_t := 0.0
var target: Player = null
var bot_aim := Vector2.RIGHT


func center() -> Vector2:
	return position + Vector2(0, -BH * 0.5)


func arm_pos() -> Vector2:
	return position + Vector2(0, -24)


func hit_test(p: Vector2) -> bool:
	return absf(p.x - position.x) < HW + 2.0 and p.y > position.y - BH - 2.0 and p.y < position.y + 2.0


func cur_key() -> String:
	if mine and slots.size() > 0:
		return str(slots[cur]["k"])
	return puppet_key


func make_slot(k: String) -> Dictionary:
	var w: Dictionary = Defs.W[k]
	var ammo: int = int(w["ammo"])
	var mg: int = mini(int(w["mag"]), ammo)
	var res := ammo - mg
	if w.get("inf", false):
		res = -1
	return {"k": k, "mag": mg, "res": res}


func respawn(p: Vector2) -> void:
	position = p
	tgt_pos = p
	alive = true
	visible = true
	hp = 100.0
	vel = Vector2.ZERO
	fuel = 100.0
	rope_on = false
	invuln = 2.0
	reload_t = 0.0
	cd = 0.3
	gcount = {"grenade": 4, "sticky": 3, "molotov": 3, "nailbomb": 3, "impact": 3}
	gsel = 0
	armor = 0.0
	streak = 0
	if mine and game.mode == 2:
		apply_gg()
	elif mine:
		slots = [make_slot("pistol"), make_slot("bat"), make_slot(Defs.random_weapon(is_bot)), make_slot(Defs.random_weapon(is_bot))]
		cur = 2


func apply_gg() -> void:
	slots = [make_slot(Defs.GG[mini(gg_level, Defs.GG.size() - 1)]), make_slot("bat")]
	cur = 0
	reload_t = 0.0


func flags() -> int:
	var f := 0
	if jet_on:
		f |= 1
	if rope_on:
		f |= 2
	if on_floor:
		f |= 4
	return f


func apply_state(p: Vector2, v: Vector2, a: Vector2, widx: int, fl: int, h: float, anchor: Vector2) -> void:
	tgt_pos = p
	vel = v
	aim = a
	puppet_key = Defs.key_at(widx)
	jet_on = (fl & 1) != 0
	rope_on = (fl & 2) != 0
	on_floor = (fl & 4) != 0
	rope_anchor = anchor
	if h < hp:
		flash = 0.15
	hp = h


# ------------------------------------------------------------------ boucle
func _physics_process(dt: float) -> void:
	flash = maxf(0.0, flash - dt)
	multi_t = maxf(0.0, multi_t - dt)
	fire_flash = maxf(0.0, fire_flash - dt)
	if game.state != "play" and game.state != "over":
		return
	if not alive:
		if mine and game.state == "play":
			respawn_t -= dt
			if respawn_t <= 0.0:
				game.do_respawn(self)
		return
	if not mine:
		tgt_pos += vel * dt
		position = position.lerp(tgt_pos, 1.0 - exp(-16.0 * dt))
		if absf(vel.x) > 20.0:
			walk_t += dt
		facing = 1 if aim.x >= 0.0 else -1
		self_modulate = Color(1, 0.5, 0.5) if flash > 0.0 else Color.WHITE
		queue_redraw()
		return
	if game.countdown > 0.0:
		queue_redraw()
		return
	if game.state == "over":
		in_move = 0.0
		in_fire = false
		in_jump = false
	invuln = maxf(0.0, invuln - dt)
	if is_bot and game.state == "play":
		ai(dt)
	step(dt)
	self_modulate = Color(1, 0.5, 0.5) if flash > 0.0 else Color.WHITE
	queue_redraw()


func step(dt: float) -> void:
	cd = maxf(0.0, cd - dt)
	gcd = maxf(0.0, gcd - dt)
	if reload_t > 0.0:
		reload_t -= dt
		if reload_t <= 0.0:
			finish_reload()
	if in_aim.length() > 0.1:
		aim = in_aim.normalized()
	facing = 1 if aim.x >= 0.0 else -1
	var tv := in_move * 185.0
	if rope_on and not on_floor:
		vel.x += in_move * 450.0 * dt
	elif on_floor:
		vel.x = move_toward(vel.x, tv, 2200.0 * dt)
	elif absf(in_move) > 0.1:
		vel.x = move_toward(vel.x, tv, 700.0 * dt)
	else:
		vel.x = move_toward(vel.x, 0.0, 120.0 * dt)
	jet_on = false
	jet_cd = maxf(0.0, jet_cd - dt)
	if rope_on:
		if in_jump:
			rope_len = maxf(30.0, rope_len - 160.0 * dt)
		if in_down:
			rope_len = minf(600.0, rope_len + 160.0 * dt)
	elif in_jump:
		if on_floor or coyote > 0.0:
			vel.y = -340.0
			coyote = 0.0
			on_floor = false
			jet_cd = 0.18
		elif fuel > 0.0 and jet_cd <= 0.0:
			jet_on = true
			vel.y -= 1650.0 * dt
			vel.y = maxf(vel.y, -330.0)
			fuel -= 38.0 * dt
	if on_floor:
		fuel = minf(100.0, fuel + 45.0 * dt)
	elif not jet_on:
		fuel = minf(100.0, fuel + 6.0 * dt)
	unstick()
	if body_blocked(position):
		stuck_t += dt
		if stuck_t > 0.7:
			stuck_t = 0.0
			position = terrain.find_spawn([])
			vel = Vector2.ZERO
			rope_on = false
	else:
		stuck_t = 0.0
	physics_move(dt)
	if on_floor:
		coyote = 0.1
	else:
		coyote = maxf(0.0, coyote - dt)
	if jet_on:
		for sx in [-3.0, 3.0]:
			game.fx.add(position + Vector2(sx, 2), Vector2(randf_range(-30, 30), randf_range(130, 210)), 0.35, Color(1.0, 0.6, 0.2, 0.85), 3.0)
		game.fx_glow.add(position + Vector2(0, 4), Vector2.ZERO, 0.08, Color(1.0, 0.55, 0.15, 0.4), 13.0)
		if randf() < 0.5:
			game.fx.smoke(position + Vector2(randf_range(-4, 4), 8), Color(0.75, 0.75, 0.75))
	if rope_on:
		if not terrain.is_solid(rope_anchor):
			rope_on = false
		else:
			var d := center() - rope_anchor
			var dist := d.length()
			if dist > rope_len and dist > 0.01:
				var n := d / dist
				position += n * (rope_len - dist)
				vel -= n * maxf(0.0, vel.dot(n))
	if absf(vel.x) > 25.0 and on_floor:
		walk_t += dt
		dust_t -= dt
		if dust_t <= 0.0:
			dust_t = 0.14
			game.fx.dust(position, 1)
	if in_fire:
		try_fire()
	else:
		latch = false
	if position.y > terrain.water_y:
		game.fx.burst(position, Color(0.7, 0.9, 1.0), 20, 250.0)
		Sfx.play("boom", -8.0, 1.6)
		game.player_died(self, last_attacker)


func body_blocked(p: Vector2) -> bool:
	if p.y - BH < -300.0:
		return true
	for ox in OX:
		for oy in OY:
			if terrain.is_solid(Vector2(p.x + ox, p.y + oy)):
				return true
	return false


func feet_solid(p: Vector2, off: float) -> bool:
	return terrain.is_solid(Vector2(p.x - HW + 2.0, p.y + off)) or terrain.is_solid(Vector2(p.x, p.y + off)) or terrain.is_solid(Vector2(p.x + HW - 2.0, p.y + off))


func find_free(center_target: Vector2) -> Vector2:
	var feet := center_target + Vector2(0, BH * 0.5)
	for r in range(0, 100, 6):
		for k in range(0, 12):
			var a := TAU * float(k) / 12.0
			var c := feet + Vector2.from_angle(a) * float(r)
			if not body_blocked(c):
				return c
	return Vector2.INF


func unstick() -> void:
	if not body_blocked(position):
		return
	for i in range(2, 44, 2):
		if not body_blocked(position + Vector2(0, -i)):
			position.y -= i
			return
	for i in range(2, 30, 2):
		if not body_blocked(position + Vector2(i, 0)):
			position.x += i
			return
		if not body_blocked(position + Vector2(-i, 0)):
			position.x -= i
			return


func physics_move(dt: float) -> void:
	vel.y += Defs.GRAVITY * dt
	vel.y = minf(vel.y, 1100.0)
	vel.x = clampf(vel.x, -1100.0, 1100.0)
	was_floor = on_floor
	var mv := vel * dt
	var n := maxi(1, int(ceil(maxf(absf(mv.x), absf(mv.y)) / 2.0)))
	var sx := mv.x / float(n)
	var sy := mv.y / float(n)
	var landed_speed := 0.0
	on_floor = false
	for i in n:
		if sx != 0.0:
			var nx := Vector2(position.x + sx, position.y)
			if not body_blocked(nx):
				position.x = nx.x
			else:
				var ok := false
				if feet_solid(position, 2.0):
					for up in range(1, 12):
						if not body_blocked(nx + Vector2(0, -up)):
							position = nx + Vector2(0, -up)
							ok = true
							break
				if not ok:
					vel.x = -vel.x * 0.2 if absf(vel.x) > 400.0 else 0.0
					sx = 0.0
		if sy != 0.0:
			var ny := Vector2(position.x, position.y + sy)
			if not body_blocked(ny):
				position.y = ny.y
			else:
				if sy > 0.0:
					landed_speed = vel.y
				vel.y = 0.0
				sy = 0.0
	if vel.y >= 0.0 and feet_solid(position, 1.0):
		on_floor = true
	elif was_floor and vel.y >= 0.0 and not rope_on:
		for d in range(2, 9):
			if feet_solid(position, float(d)):
				position.y += d - 1
				on_floor = true
				break
	if landed_speed > 240.0:
		game.fx.dust(position, 6)
	if landed_speed > 620.0 and not rope_on:
		apply_damage((landed_speed - 620.0) * 0.1, -1, Vector2.ZERO)


func apply_damage(dmg: float, attacker: int, impulse: Vector2) -> void:
	if not alive or invuln > 0.0 or game.state != "play":
		return
	if team > 0 and attacker >= 0 and attacker != pid:
		var ap = game.players.get(attacker)
		if ap != null and ap.team == team:
			return
	if armor > 0.0:
		armor = maxf(0.0, armor - dmg * 0.7)
		dmg *= 0.5
	if not is_bot:
		game.on_local_hit(attacker)
	hp -= dmg
	vel += impulse
	if impulse.y < -60.0:
		on_floor = false
	flash = 0.15
	if attacker >= 0 and attacker != pid:
		last_attacker = attacker
	Sfx.play("hit", -4.0)
	game.fx.blood(center())
	if hp <= 0.0:
		hp = 0.0
		game.player_died(self, last_attacker)


# ------------------------------------------------------------------ armes
func try_fire() -> void:
	if slots.is_empty():
		return
	var s: Dictionary = slots[cur]
	var w: Dictionary = Defs.W[s["k"]]
	var auto: bool = w.get("auto", false)
	if not auto and latch:
		return
	if cd > 0.0 or reload_t > 0.0:
		return
	if int(s["mag"]) <= 0:
		start_reload()
		return
	latch = true
	s["mag"] = int(s["mag"]) - 1
	cd = float(w["cd"])
	fire_flash = 0.07
	var k: String = s["k"]
	game.fire_weapon(self, k)
	if int(s["mag"]) == 0:
		if int(s["res"]) == 0:
			slots.remove_at(cur)
			cur = clampi(cur, 0, slots.size() - 1)
			reload_t = 0.0
		else:
			start_reload()


func start_reload() -> void:
	if reload_t > 0.0 or slots.is_empty():
		return
	var s: Dictionary = slots[cur]
	var w: Dictionary = Defs.W[s["k"]]
	if int(s["mag"]) >= int(w["mag"]) or int(s["res"]) == 0:
		return
	reload_t = float(w["rl"])
	if not is_bot:
		Sfx.play("reload", -6.0)


func finish_reload() -> void:
	if slots.is_empty():
		return
	var s: Dictionary = slots[cur]
	var w: Dictionary = Defs.W[s["k"]]
	var need := int(w["mag"]) - int(s["mag"])
	if int(s["res"]) >= 0:
		need = mini(need, int(s["res"]))
		s["res"] = int(s["res"]) - need
	s["mag"] = int(s["mag"]) + need


func select_slot(i: int) -> void:
	if i < 0 or i >= slots.size() or i == cur:
		return
	cur = i
	reload_t = 0.0
	latch = true


func swap_next() -> void:
	if slots.size() > 1:
		select_slot((cur + 1) % slots.size())


func add_weapon(k: String) -> void:
	var w: Dictionary = Defs.W[k]
	for s in slots:
		if s["k"] == k:
			s["res"] = int(s["res"]) + int(w["ammo"])
			return
	if slots.size() >= 5:
		slots[cur] = make_slot(k)
	else:
		slots.append(make_slot(k))
		cur = slots.size() - 1
	reload_t = 0.0


func total_grenades() -> int:
	var n := 0
	for k in gcount:
		n += int(gcount[k])
	return n


func pick_grenade() -> String:
	for i in Defs.GRENADES.size():
		var k: String = Defs.GRENADES[(gsel + i) % Defs.GRENADES.size()]
		if int(gcount.get(k, 0)) > 0:
			gsel = (gsel + i) % Defs.GRENADES.size()
			return k
	return ""


func cycle_grenade() -> void:
	gsel = (gsel + 1) % Defs.GRENADES.size()


func toggle_rope() -> void:
	if rope_on:
		rope_on = false
		return
	var c := arm_pos()
	var hit := terrain.raycast(c, aim, 520.0)
	if is_finite(hit.x):
		rope_on = true
		rope_anchor = hit
		rope_len = maxf(30.0, c.distance_to(hit))
		Sfx.play("bounce", -4.0, 1.5)


# ------------------------------------------------------------------ IA
func ai(dt: float) -> void:
	ai_t -= dt
	if ai_t <= 0.0:
		ai_t = randf_range(0.25, 0.6)
		target = game.nearest_enemy_to(position, pid)
		if target != null and position.distance_to(target.position) < 70.0:
			select_slot(1)
		elif randf() < 0.25 and slots.size() > 1:
			var i := randi() % slots.size()
			if slots[i]["k"] != "tele" and slots[i]["k"] != "bat":
				select_slot(i)
	in_fire = false
	in_jump = false
	in_down = false
	var crate = game.nearest_crate(position)
	var seek := false
	if crate != null:
		var cdv: Vector2 = crate.position - center()
		seek = hp < 60.0 or cdv.length() < 420.0 or target == null or not target.alive
		if seek:
			in_move = signf(cdv.x) if absf(cdv.x) > 8.0 else 0.0
			if cdv.y < -50.0 and fuel > 12.0:
				in_jump = true
			elif on_floor and body_blocked(position + Vector2(in_move * 8.0, 0.0)):
				in_jump = true
	if target == null or not target.alive or slots.is_empty():
		if not seek:
			in_move = 0.0
		return
	var c := center()
	var tc := target.center()
	var d := tc - c
	var dist := d.length()
	var dirx := signf(d.x)
	var want := 0.0
	if dist > 330.0:
		want = dirx
	elif dist < 120.0:
		want = -dirx * 0.7
	else:
		want = dirx * 0.5 * (1.0 if int(Time.get_ticks_msec() / 1500 + pid) % 2 == 0 else -1.0)
	if not seek:
		in_move = want
	if want != 0.0 and on_floor and body_blocked(position + Vector2(want * 8.0, 0.0)):
		in_jump = true
	if d.y < -70.0 and fuel > 12.0:
		in_jump = true
	var key: String = slots[cur]["k"]
	var w: Dictionary = Defs.W[key]
	var t: String = w["t"]
	var lob := t == "grenade" or t == "cluster" or t == "dyn" or t == "mine" or t == "flare" or t == "sheep"
	var aim_t := tc
	if lob:
		aim_t.y -= dist * 0.28
	elif float(w.get("grav", 0.0)) > 0.0:
		aim_t.y -= dist * 0.05
	var tm := float(Time.get_ticks_msec())
	aim_t += Vector2(sin(tm * 0.003 + pid), cos(tm * 0.004 + pid)) * (12.0 + dist * 0.02) * [2.2, 1.0, 0.35][clampi(skill, 0, 2)]
	var wa := (aim_t - arm_pos()).normalized()
	bot_aim = bot_aim.slerp(wa, minf(1.0, [4.0, 7.0, 12.0][clampi(skill, 0, 2)] * dt))
	in_aim = bot_aim
	var blocked := terrain.raycast(arm_pos(), d.normalized(), maxf(10.0, dist - 10.0)).is_finite()
	var in_range := dist < 900.0
	if key == "bat":
		in_range = dist < 60.0
	elif lob:
		in_range = dist < 650.0 and dist > 120.0
	elif t == "rocket":
		in_range = dist > 140.0 and dist < 900.0
	elif t == "mine" or t == "dyn":
		in_range = dist < 220.0
	elif t == "flame" or key == "shotgun":
		in_range = dist < 260.0
	var thr: float = [0.9, 0.95, 0.98][clampi(skill, 0, 2)]
	var f: bool = (not blocked) and in_range and bot_aim.dot(wa) > thr
	if f and not bool(w.get("auto", false)):
		f = Engine.get_physics_frames() % 8 < 4
	in_fire = f
	if int(slots[cur]["mag"]) == 0 and reload_t <= 0.0:
		start_reload()
	if total_grenades() > 0 and gcd <= 0.0 and not blocked and dist > 160.0 and dist < 500.0 and randf() < 0.6 * dt:
		game.throw_grenade(self)


# ------------------------------------------------------------------ dessin
func _draw() -> void:
	if not alive:
		return
	var moving := absf(vel.x) > 25.0
	var a := 1.0
	if invuln > 0.0 and int(invuln * 12.0) % 2 == 0:
		a = 0.45
	if rope_on:
		draw_line(Vector2(0, -24), to_local(rope_anchor), Color("#e8d8a0"), 2.0)
		draw_circle(to_local(rope_anchor), 3.0, Color("#bbbbbb"))
	CharArt.draw(self, skin, facing, aim, walk_t, moving, not on_floor, cur_key(), fire_flash, a, Vector2.ZERO, 1.0, jet_on, Defs.team_col(team))
	var font := ThemeDB.fallback_font
	var col := Color(1, 1, 1, 0.9) if mine and not is_bot else Color(1, 0.85, 0.85, 0.85)
	if team > 0:
		col = Defs.team_col(team).lightened(0.25)
	draw_string(font, Vector2(-60, -62), pname, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 14, col)
	var f := clampf(hp / 100.0, 0.0, 1.0)
	draw_rect(Rect2(-18, -57, 36, 4), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-18, -57, 36.0 * f, 4), Color(1.0 - f, 0.3 + 0.7 * f, 0.2))
	if mine and not is_bot:
		draw_colored_polygon(PackedVector2Array([Vector2(-5, -73), Vector2(5, -73), Vector2(0, -66)]), Color("#ffd34a"))
	elif team > 0:
		draw_colored_polygon(PackedVector2Array([Vector2(-4, -72), Vector2(4, -72), Vector2(0, -66)]), Defs.team_col(team))
	if armor > 0.0:
		draw_rect(Rect2(-18, -53, 36.0 * clampf(armor / 100.0, 0.0, 1.0), 2), Color("#6a8cc8"))
