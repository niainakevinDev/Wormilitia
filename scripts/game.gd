class_name Game
extends Node2D
## Monde de jeu : terrain, joueurs, projectiles, caisses, RPC réseau, caméra, fin de partie.

signal quit_requested

var settings := {}
var state := "load"            # load / ready / play / over
var terrain: Terrain
var fx: Fx
var cam: Camera2D
var bg: Backdrop
var hud: Hud
var players := {}
var projs := {}
var crates := {}
var local: Player = null
var crate_layer: Node2D
var player_layer: Node2D
var proj_layer: Node2D
var ui_layer: CanvasLayer
var load_label: Label
var overlay: Control = null
var match_t := 0.0
var time_limit := 0.0
var frag_limit := 15
var sync_t := 0.0
var crate_t := 4.0
var crate_id := 0
var shake := 0.0
var feed: Array = []
var show_board := false
var end_shown := false
var notice := ""
var notice_t := 0.0
var mode := 0
var diff := 1
var team_score := {1: 0, 2: 0}
var countdown := 0.0
var decals: Decals
var props: Props
var fx_glow: Fx
var ann_text := ""
var ann_t := 0.0
var ann_col := Color.WHITE
var hit_t := 0.0
var hit_ang := 0.0
var hit_dir := false
var hit_mark_t := 0.0
var flash_a := 0.0
var first_blood := true
var light_t := 0.0


func is_auth() -> bool:
	return (not Net.online) or Net.is_host


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# ------------------------------------------------------------------ mise en place
func setup(st: Dictionary) -> void:
	settings = st
	mode = int(st.get("mode", 0))
	diff = int(st.get("diff", 1))
	frag_limit = int(st["frags"])
	time_limit = float(st["time"]) * 60.0
	var bgl := CanvasLayer.new()
	bgl.layer = -10
	add_child(bgl)
	bg = Backdrop.new()
	bg.map_type = int(st["map"])
	bgl.add_child(bg)
	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_right = Defs.WORLD_W
	cam.limit_top = -300
	cam.limit_bottom = Defs.WORLD_H + 80
	cam.global_position = Vector2(Defs.WORLD_W * 0.5, Defs.WORLD_H * 0.5)
	add_child(cam)
	bg.cam = cam
	terrain = Terrain.new()
	add_child(terrain)
	props = Props.new()
	add_child(props)
	decals = Decals.new()
	add_child(decals)
	crate_layer = Node2D.new()
	add_child(crate_layer)
	player_layer = Node2D.new()
	add_child(player_layer)
	proj_layer = Node2D.new()
	add_child(proj_layer)
	fx = Fx.new()
	add_child(fx)
	fx_glow = Fx.new()
	var cm := CanvasItemMaterial.new()
	cm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	fx_glow.material = cm
	add_child(fx_glow)
	var gl := CanvasLayer.new()
	gl.layer = 3
	add_child(gl)
	var gr := ColorRect.new()
	gr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gm := ShaderMaterial.new()
	gm.shader = load("res://shaders/grade.gdshader")
	gr.material = gm
	gl.add_child(gr)
	gr.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	hud = Hud.new()
	hud.game = self
	hud.visible = false
	ui_layer.add_child(hud)
	load_label = UI.label(ui_layer, "Génération du terrain…", 40)
	load_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	load_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	load_label.theme = UI.make_theme()
	terrain.progressed.connect(func(p: float): load_label.text = "Génération du terrain… %d%%" % int(p * 100.0))
	await terrain.generate(int(st["seed"]), int(st["map"]))
	cam.make_current()
	fx.water_y = terrain.water_y
	fx.lava = terrain.liquid == "lava"
	fx.terrain = terrain
	props.build(terrain, int(st["map"]))
	var pidx := 0
	for e in st["players"]:
		_spawn_player_node(e, pidx)
		pidx += 1
	load_label.text = "En attente des autres joueurs…"
	hud.visible = true
	state = "ready"
	Net.go.connect(_on_go, CONNECT_ONE_SHOT)
	if Net.online:
		Net.report_ready()
	else:
		_on_go()


func _spawn_player_node(e: Dictionary, idx: int) -> void:
	var p := Player.new()
	p.game = self
	p.terrain = terrain
	p.pid = int(e["pid"])
	p.auth_peer = int(e["peer"])
	p.pname = str(e["name"])
	p.skin = int(e["skin"])
	p.is_bot = bool(e["bot"])
	p.mine = p.auth_peer == Net.my_id()
	p.skill = diff
	if mode == 1:
		p.team = 1 + idx % 2
	p.visible = false
	player_layer.add_child(p)
	players[p.pid] = p
	if p.mine and not p.is_bot:
		local = p


func _on_go() -> void:
	if is_instance_valid(load_label):
		load_label.queue_free()
	state = "play"
	countdown = 3.0
	Sfx.play_music("combat")
	match_t = time_limit
	if not hud.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	for p in players.values():
		if p.mine:
			do_respawn(p)
	if local != null:
		cam.global_position = local.position


func on_peer_left(id: int) -> void:
	for pid in players.keys():
		var p: Player = players[pid]
		if p.auth_peer == id:
			add_feed("%s a quitté la partie" % p.pname)
			p.queue_free()
			players.erase(pid)


# ------------------------------------------------------------------ helpers réseau
func bcast(method: String, args: Array) -> void:
	callv(method, args)
	if Net.online:
		callv("rpc", [method] + args)


func to(peer: int, method: String, args: Array) -> void:
	if (not Net.online) or peer == Net.my_id():
		callv(method, args)
	else:
		callv("rpc_id", [peer, method] + args)


func new_id(pid: int) -> int:
	var p: Player = players.get(pid)
	if p == null:
		return pid * 1000000
	p.next_id += 1
	return pid * 1000000 + p.next_id


func add_feed(s: String) -> void:
	feed.append({"t": s, "age": 0.0})
	if feed.size() > 5:
		feed.pop_front()


func popup(pos: Vector2, s: String, col: Color) -> void:
	fx.popup(pos, s, col)


func say(s: String) -> void:
	notice = s
	notice_t = 2.5


func nearest_enemy_to(pos: Vector2, exclude_pid: int):
	var best = null
	var bd := 1e9
	var me: Player = players.get(exclude_pid)
	for p in players.values():
		if p.pid == exclude_pid or not p.alive:
			continue
		if me != null and me.team > 0 and p.team == me.team:
			continue
		var d := pos.distance_to(p.position)
		if d < bd:
			bd = d
			best = p
	return best


func nearest_crate(pos: Vector2):
	var best = null
	var bd := 1e9
	for c in crates.values():
		if c.claimed:
			continue
		var d := pos.distance_to(c.position)
		if d < bd:
			bd = d
			best = c
	return best


func announce(text: String, col: Color) -> void:
	ann_text = text
	ann_col = col
	ann_t = 2.2
	Sfx.play("announce", -4.0)


func hit_mark(owner_pid: int) -> void:
	if local != null and owner_pid == local.pid:
		hit_mark_t = 0.18


func on_local_hit(attacker: int) -> void:
	hit_t = 0.45
	var a: Player = players.get(attacker)
	if a != null and local != null:
		hit_ang = (a.center() - local.center()).angle()
		hit_dir = true
	else:
		hit_dir = false


func surface_decals(pos: Vector2, reach: float, col: Color, n: int, rmin: float, rmax: float) -> void:
	for i in n:
		var d := Vector2.from_angle(randf() * TAU)
		var hit := terrain.raycast(pos, d, reach)
		if is_finite(hit.x):
			decals.add_decal(hit - d * 1.0, randf_range(rmin, rmax), col)


func snd_vol(pos: Vector2, base: float = 0.0) -> float:
	var d := pos.distance_to(cam.get_screen_center_position())
	return base - clampf(d / 120.0, 0.0, 40.0)


# ------------------------------------------------------------------ boucle
func _process(dt: float) -> void:
	if cam == null:
		return
	var vp := get_viewport_rect().size
	var z := vp.y / 540.0
	cam.zoom = Vector2(z, z)
	var target := cam.global_position
	if local != null and local.alive:
		var look := 40.0
		var wk := local.cur_key()
		if wk == "sniper" or wk == "dmr" or wk == "railgun":
			look = 230.0
		target = local.position + Vector2(0, -20) + local.aim * look
	elif local != null:
		var kp: Player = players.get(local.last_attacker)
		if kp != null and kp.alive:
			target = kp.position
	cam.global_position = cam.global_position.lerp(target, 1.0 - exp(-7.0 * dt))
	cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	shake = maxf(0.0, shake - 30.0 * dt)
	for e in feed:
		e["age"] += dt
	while feed.size() > 0 and float(feed[0]["age"]) > 6.0:
		feed.pop_front()
	notice_t = maxf(0.0, notice_t - dt)
	ann_t = maxf(0.0, ann_t - dt)
	hit_t = maxf(0.0, hit_t - dt)
	hit_mark_t = maxf(0.0, hit_mark_t - dt)
	flash_a = maxf(0.0, flash_a - dt * 1.6)
	if state == "play" and countdown > 0.0:
		var before := countdown
		countdown = maxf(0.0, countdown - dt)
		if int(ceil(before)) != int(ceil(countdown)) and countdown > 0.0:
			Sfx.play("pickup", -6.0, 0.8)
		if countdown <= 0.0:
			Sfx.play("announce", -2.0, 1.3)
	light_t -= dt
	if light_t <= 0.0 and props != null and props.lights.size() > 0:
		light_t = 0.07
		var li: Dictionary = props.lights[randi() % props.lights.size()]
		var lp: Vector2 = li["p"]
		if lp.distance_to(cam.global_position) < 900.0:
			var lc: Color = li["c"]
			fx.add(lp, Vector2(randf_range(-10, 10), randf_range(-50, -20)), 0.4, Color(lc.r, lc.g * 0.8, 0.1, 0.8), 3.5, -40.0)
			fx_glow.add(lp, Vector2.ZERO, 0.1, Color(lc.r, lc.g, lc.b, 0.25), 18.0)


func _physics_process(dt: float) -> void:
	if state != "play" or countdown > 0.0:
		return
	update_local_input()
	if time_limit > 0.0:
		match_t -= dt
		if match_t <= 0.0 and is_auth() and not end_shown:
			bcast("r_end", [])
	sync_t -= dt
	if sync_t <= 0.0 and Net.online:
		sync_t = 0.05
		for p in players.values():
			if p.mine and p.alive:
				rpc("r_state", p.pid, p.position, p.vel, p.aim, Defs.key_index(p.cur_key()), p.flags(), p.hp, p.rope_anchor)
	if is_auth():
		crate_t -= dt
		if crate_t <= 0.0:
			crate_t = randf_range(6.0, 10.0)
			if crates.size() < 6:
				spawn_crate()
	for p in players.values():
		if p.mine and p.alive:
			for c in crates.values():
				if not c.claimed and p.center().distance_to(c.position) < 30.0:
					c.claimed = true
					bcast("r_pickup", [c.id, p.pid])


func spawn_crate() -> void:
	crate_id += 1
	var kinds := ["weapon", "weapon", "weapon", "health", "ammo", "armor"]
	if mode == 2:
		kinds = ["health", "ammo", "armor", "ammo"]
	var kind: String = kinds[randi() % kinds.size()]
	var key: String = Defs.POOL[randi() % Defs.POOL.size()]
	var pos := Vector2(randf_range(100.0, Defs.WORLD_W - 100.0), -40.0)
	if randf() < 0.6:
		pos = terrain.find_spawn([]) + Vector2(0, -14)
	bcast("r_crate", [crate_id, pos, kind, key])


func update_local_input() -> void:
	var p := local
	if p == null or not p.alive:
		return
	if overlay != null:
		p.in_move = 0.0
		p.in_fire = false
		p.in_jump = false
		return
	if hud.touch_mode:
		var mv := hud.move
		p.in_move = mv.x if absf(mv.x) > 0.25 else 0.0
		p.in_jump = mv.y < -0.55
		p.in_down = mv.y > 0.55
		if hud.aim_v.length() > 0.2:
			p.in_aim = hud.aim_v.normalized()
		else:
			p.in_aim = Vector2.ZERO
		p.in_fire = hud.aim_v.length() > 0.6
		if hud.pressed.get("swap", false):
			p.swap_next()
		if hud.pressed.get("reload", false):
			p.start_reload()
		if hud.pressed.get("rope", false):
			p.toggle_rope()
		if hud.pressed.get("gren", false):
			throw_grenade(p)
		if hud.pressed.get("gtype", false):
			p.cycle_grenade()
		if hud.pressed.get("menu", false):
			toggle_pause()
		hud.pressed.clear()
	else:
		var mv2 := 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			mv2 -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			mv2 += 1.0
		p.in_move = mv2
		p.in_jump = Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_SPACE)
		p.in_down = Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
		p.in_aim = (get_global_mouse_position() - p.arm_pos()).normalized()
		p.in_fire = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		show_board = Input.is_key_pressed(KEY_TAB)


func _input(event: InputEvent) -> void:
	if state != "play":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			toggle_pause()
			return
		var p := local
		if p == null or not p.alive or overlay != null:
			return
		match event.keycode:
			KEY_Q:
				p.swap_next()
			KEY_R:
				p.start_reload()
			KEY_E:
				p.toggle_rope()
			KEY_G:
				throw_grenade(p)
			KEY_1:
				p.select_slot(0)
			KEY_2:
				p.select_slot(1)
			KEY_3:
				p.select_slot(2)
			KEY_4:
				p.select_slot(3)
			KEY_5:
				p.select_slot(4)
			KEY_H:
				p.cycle_grenade()
	elif event is InputEventMouseButton and event.pressed and not hud.touch_mode:
		if local != null and local.alive and overlay == null:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				local.swap_next()


# ------------------------------------------------------------------ tir
func fire_weapon(p: Player, key: String) -> void:
	var w: Dictionary = Defs.W[key]
	var t: String = w["t"]
	var dir := p.aim.normalized()
	var origin := p.arm_pos()
	var muzzle := origin + dir * (float(w.get("len", 14)) + 8.0)
	if terrain.is_solid(muzzle):
		muzzle = origin
	match t:
		"tele":
			var hit := terrain.raycast(origin, dir, float(w["range"]))
			var dest := origin + dir * float(w["range"])
			if is_finite(hit.x):
				dest = hit - dir * 14.0
			var spot := p.find_free(dest)
			if is_finite(spot.x):
				fx.burst(p.position + Vector2(0, -16), Color("#b06aff"), 20, 200.0)
				p.position = spot
				p.vel = Vector2.ZERO
				p.rope_on = false
				fx.burst(p.position + Vector2(0, -16), Color("#b06aff"), 20, 200.0)
				Sfx.play("spawn", 0.0, 1.4)
			else:
				if not p.is_bot:
					say("Téléportation impossible ici")
		"melee":
			Sfx.play("bat", -2.0)
			fx.add(origin + dir * 30.0, Vector2.ZERO, 0.12, Color(1, 1, 1, 0.6), 18.0)
			for q in players.values():
				if q.pid == p.pid or not q.alive or (p.team > 0 and q.team == p.team):
					continue
				var rel: Vector2 = q.center() - (origin + dir * 20.0)
				if rel.length() < float(w["range"]) and rel.normalized().dot(dir) > 0.2:
					var dmg := float(w["dmg"])
					to(q.auth_peer, "r_damage", [q.pid, dmg, p.pid, dir * float(w["kb"]) + Vector2(0, -160)])
					popup(q.center() + Vector2(0, -20), str(int(dmg)), Color(1, 0.9, 0.3))
		_:
			var n := int(w.get("pel", 1))
			for i in n:
				var a := dir.rotated(deg_to_rad(randf_range(-1.0, 1.0) * float(w.get("spr", 0.0))))
				var v := a * float(w.get("spd", 600.0))
				if t in ["grenade", "cluster", "dyn", "mine", "sheep", "flare"]:
					v += p.vel * 0.5
				bcast("r_fire", [p.pid, key, muzzle, v, new_id(p.pid)])
	if t == "rocket" and not p.on_floor:
		p.vel -= dir * 60.0


func BH_HALF() -> float:
	return Player.BH * 0.5


func throw_grenade(p: Player) -> void:
	if p.gcd > 0.0 or not p.alive:
		return
	var k := p.pick_grenade()
	if k == "":
		if not p.is_bot:
			say("Plus de grenades !")
		return
	p.gcount[k] = int(p.gcount[k]) - 1
	p.gcd = 0.7
	var d := p.aim.normalized()
	var sp := float(Defs.W[k].get("spd", 600.0)) * 0.9
	bcast("r_fire", [p.pid, k, p.arm_pos() + d * 12.0, d * sp + p.vel * 0.5, new_id(p.pid)])


@rpc("any_peer", "call_remote", "reliable")
func r_fire(pid: int, key: String, pos: Vector2, vel: Vector2, id: int) -> void:
	if not Defs.W.has(key):
		return
	var w: Dictionary = Defs.W[key]
	var owner_p: Player = players.get(pid)
	if owner_p == null:
		return
	if str(w["t"]) == "beam":
		do_beam(owner_p, key, w, pos, vel.normalized())
		return
	if projs.size() > 250:
		var first = projs.keys()[0]
		projs[first].queue_free()
		projs.erase(first)
	var pr := Proj.new()
	pr.setup(self, pid, key, w, pos, vel, id)
	projs[id] = pr
	proj_layer.add_child(pr)
	if str(w["t"]) == "fire" or key == "nail":
		return
	fx.muzzle(pos, vel.normalized())
	fx_glow.add(pos, Vector2.ZERO, 0.06, Color(1.0, 0.8, 0.4, 0.45), 22.0)
	if str(w["t"]) == "bullet" and key != "crossbow" and key != "shuriken":
		var dn := vel.normalized()
		fx.add(pos - dn * 8.0, Vector2(-dn.y * 60.0 + randf_range(-30.0, 30.0), -randf_range(80.0, 170.0)), 0.7, Color("#d8b050"), 2.2, 900.0)
	var snd := "throw"
	match str(w["t"]):
		"bullet":
			snd = "heavy" if key == "sniper" or key == "shotgun" or key == "crossbow" else "shot"
		"rocket", "plasma":
			snd = "heavy"
		"flame":
			snd = ""
	if snd != "" and (str(w["t"]) != "flame" or randf() < 0.1):
		Sfx.play(snd, snd_vol(pos, -4.0))


func do_beam(p: Player, key: String, w: Dictionary, from: Vector2, dir: Vector2) -> void:
	var rng := float(w["range"])
	var pierce := bool(w.get("pierce", false))
	var tunnel := float(w.get("tunnel", 0.0))
	var end := from + dir * rng
	var d := 0.0
	var hit_list: Array = []
	var owner_mine := p.mine
	while d < rng:
		var pt := from + dir * d
		if terrain.is_solid(pt):
			if pierce and tunnel > 0.0:
				terrain.carve(pt, tunnel)
				d += tunnel * 0.8
				continue
			end = pt
			break
		for q in players.values():
			if q.pid == p.pid or not q.alive or hit_list.has(q.pid) or (p.team > 0 and q.team == p.team):
				continue
			if q.hit_test(pt):
				hit_list.append(q.pid)
				if owner_mine:
					var dmg := float(w["dmg"])
					hit_mark(p.pid)
					to(q.auth_peer, "r_damage", [q.pid, dmg, p.pid, dir * float(w.get("kb", 20.0))])
					popup(q.center() + Vector2(0, -20), str(int(dmg)), Color(1, 0.9, 0.3))
				if not pierce:
					end = pt
					d = rng
		d += 4.0
	var col := Defs.col(str(w.get("col", "#ff3355")))
	if key == "tesla":
		var prev := from
		var perp := Vector2(-dir.y, dir.x)
		var seg := 7
		for k in range(1, seg + 1):
			var nxt := from + (end - from) * (float(k) / seg)
			if k < seg:
				nxt += perp * randf_range(-9.0, 9.0)
			fx.beam(prev, nxt, col)
			prev = nxt
	else:
		fx.beam(from, end, col)
	fx_glow.beam(from, end, col)
	fx.sparks(end, dir)
	Sfx.play("laser", snd_vol(from, -6.0), 0.7 if pierce else 1.0)
	if pierce:
		shake = maxf(shake, 4.0)


@rpc("any_peer", "call_remote", "reliable")
func r_rm(id: int, pos: Vector2) -> void:
	fx.sparks(pos, Vector2.UP)
	if projs.has(id):
		var pr: Proj = projs[id]
		projs.erase(id)
		pr.dead = true
		pr.queue_free()


func explode_proj(pr: Proj) -> void:
	if pr.dead:
		return
	var w := pr.w
	var t := pr.t
	if t == "flare":
		bcast("r_rm", [pr.id, pr.position])
		for i in 6:
			var x := pr.position.x + (float(i) - 2.5) * 60.0
			var y := maxf(-60.0, pr.position.y - 650.0)
			bcast("r_fire", [pr.owner_pid, "airmissile", Vector2(x, y), Vector2(randf_range(-20.0, 20.0), 420.0), new_id(pr.owner_pid)])
		return
	var rad := float(w.get("rad", 60.0))
	var dmg := float(w.get("dmg", 50.0))
	var kb := float(w.get("kb", dmg * 7.0))
	var pos := pr.position
	var kids := int(w.get("kids", 0))
	var kid := str(w.get("kid", ""))
	var opid := pr.owner_pid
	var pid_proj := pr.id
	bcast("r_explode", [pos, rad, dmg, kb, opid, pid_proj])
	if kids > 0:
		var ks := float(w.get("kspread", 1.1))
		var smin := float(w.get("kmin", 200.0))
		var smax := float(w.get("kmax", 420.0))
		for i in kids:
			var v := Vector2.from_angle(-PI * 0.5 + randf_range(-ks, ks)) * randf_range(smin, smax)
			bcast("r_fire", [opid, kid, pos + Vector2(0, -6), v, new_id(opid)])


@rpc("any_peer", "call_remote", "reliable")
func r_explode(pos: Vector2, rad: float, dmg: float, kb: float, attacker: int, proj_id: int) -> void:
	if dmg > 0.0 or rad > 12.0:
		fx.explosion(pos, rad)
		Sfx.play("boom", snd_vol(pos, 0.0), clampf(120.0 / rad, 0.6, 1.8))
	else:
		fx.sparks(pos, Vector2.UP)
	var dist := pos.distance_to(cam.get_screen_center_position())
	shake = maxf(shake, clampf(rad * 0.12 * (1.0 - dist / 1200.0), 0.0, 14.0))
	if dmg > 0.0 or rad > 12.0:
		surface_decals(pos, rad * 0.9, Color(0.05, 0.04, 0.04, 0.5), mini(14, int(rad / 6.0) + 2), rad * 0.08, rad * 0.2)
		fx_glow.add(pos, Vector2.ZERO, 0.3, Color(1.0, 0.7, 0.3, 0.5), rad * 1.4)
		if rad >= 100.0:
			flash_a = maxf(flash_a, clampf(rad / 320.0, 0.0, 0.85) * clampf(1.0 - dist / 1400.0, 0.0, 1.0))
	if projs.has(proj_id):
		var pr: Proj = projs[proj_id]
		projs.erase(proj_id)
		pr.dead = true
		pr.queue_free()
	if dmg <= 0.0:
		return
	for p in players.values():
		if not p.mine or not p.alive:
			continue
		var c: Vector2 = p.center()
		var d := c.distance_to(pos)
		var reach := rad + 14.0
		if d < reach:
			var f := 1.0 - d / reach
			var dm := dmg * f
			if p.pid == attacker:
				dm *= 0.6
			var dir := (c - pos).normalized() if d > 1.0 else Vector2.UP
			p.apply_damage(dm, attacker, dir * kb * (0.4 + 0.6 * f) + Vector2(0, -80.0 * f))


@rpc("any_peer", "call_remote", "reliable")
func r_damage(vpid: int, dmg: float, attacker: int, impulse: Vector2) -> void:
	var p: Player = players.get(vpid)
	if p == null or not p.mine:
		return
	p.apply_damage(dmg, attacker, impulse)


# ------------------------------------------------------------------ vie / mort
func do_respawn(p: Player) -> void:
	var avoid: Array = []
	for q in players.values():
		if q.alive:
			avoid.append(q.position)
	bcast("r_spawn", [p.pid, terrain.find_spawn(avoid)])


@rpc("any_peer", "call_remote", "reliable")
func r_spawn(pid: int, pos: Vector2) -> void:
	var p: Player = players.get(pid)
	if p == null:
		return
	p.respawn(pos)
	fx.burst(pos + Vector2(0, -16), Color(0.6, 0.9, 1.0), 16, 160.0)
	Sfx.play("spawn", snd_vol(pos, -8.0))


func player_died(p: Player, attacker: int) -> void:
	if not p.alive:
		return
	bcast("r_died", [p.pid, attacker])


@rpc("any_peer", "call_remote", "reliable")
func r_died(vpid: int, attacker: int) -> void:
	var v: Player = players.get(vpid)
	if v == null or not v.alive:
		return
	v.alive = false
	v.visible = false
	v.deaths += 1
	v.respawn_t = 3.0
	v.rope_on = false
	v.streak = 0
	var a: Player = players.get(attacker)
	var end_now := false
	if a != null and a != v:
		a.kills += 1
		a.streak += 1
		a.multi_n = a.multi_n + 1 if a.multi_t > 0.0 else 1
		a.multi_t = 3.0
		if a.team > 0:
			team_score[a.team] = int(team_score[a.team]) + 1
		add_feed("%s a éliminé %s" % [a.pname, v.pname])
		if first_blood:
			first_blood = false
			announce("PREMIER SANG", Color("#e06a50"))
		elif a.mine and not a.is_bot and a.multi_n >= 2:
			var txt := ["", "", "DOUBLE ÉLIMINATION", "TRIPLE ÉLIMINATION", "MULTI-ÉLIMINATION", "ÉLIMINATION MONSTRE"]
			announce(txt[mini(a.multi_n, 5)], UI.ACCENT)
		if a.streak == 5 or a.streak == 10:
			announce("%s EST IMPARABLE !" % a.pname.to_upper(), Color("#e06a50"))
		if mode == 2:
			a.gg_level += 1
			if a.mine:
				a.apply_gg()
			if a.gg_level >= Defs.GG.size():
				end_now = true
		elif mode == 1:
			if int(team_score[a.team]) >= frag_limit * 2:
				end_now = true
		elif a.kills >= frag_limit:
			end_now = true
	else:
		v.kills -= 1
		add_feed("%s s'est éliminé" % v.pname)
		if mode == 2:
			v.gg_level = maxi(0, v.gg_level - 1)
	var body: Color = Defs.col(str(Defs.SKINS[v.skin % Defs.SKINS.size()]["body"]))
	var skc: Color = Defs.col(str(Defs.SKINS[v.skin % Defs.SKINS.size()]["skin"]))
	fx.gibs(v.center(), body, skc)
	surface_decals(v.center(), 50.0, Color(0.55, 0.04, 0.06, 0.8), 9, 2.0, 6.0)
	Sfx.play("die", snd_vol(v.position))
	shake = maxf(shake, 6.0)
	if end_now and is_auth() and not end_shown:
		bcast("r_end", [])


@rpc("any_peer", "call_remote", "unreliable")
func r_state(pid: int, pos: Vector2, vel: Vector2, aim: Vector2, widx: int, fl: int, hp: float, anchor: Vector2) -> void:
	var p: Player = players.get(pid)
	if p == null or p.mine or not p.alive:
		return
	p.apply_state(pos, vel, aim, widx, fl, hp, anchor)


# ------------------------------------------------------------------ caisses
@rpc("any_peer", "call_remote", "reliable")
func r_crate(cid: int, pos: Vector2, kind: String, key: String) -> void:
	var c := Crate.new()
	c.id = cid
	c.kind = kind
	c.key = key
	c.terrain = terrain
	c.position = pos
	crate_layer.add_child(c)
	crates[cid] = c


@rpc("any_peer", "call_remote", "reliable")
func r_pickup(cid: int, pid: int) -> void:
	var c: Crate = crates.get(cid)
	if c == null:
		return
	crates.erase(cid)
	var p: Player = players.get(pid)
	fx.burst(c.position, Color(1, 1, 0.5), 14, 180.0)
	if p != null and p.mine:
		match c.kind:
			"health":
				p.hp = minf(100.0, p.hp + 50.0)
				if not p.is_bot:
					say("+50 PV")
			"armor":
				p.armor = minf(100.0, p.armor + 60.0)
				if not p.is_bot:
					say("+60 BLINDAGE")
			"ammo":
				for s in p.slots:
					var w: Dictionary = Defs.W[s["k"]]
					if int(s["res"]) >= 0:
						s["res"] = maxi(int(s["res"]), int(w["ammo"]))
				for gk in p.gcount:
					p.gcount[gk] = mini(8, int(p.gcount[gk]) + 2)
				if not p.is_bot:
					say("Munitions !")
			_:
				p.add_weapon(c.key)
				if not p.is_bot:
					say("Nouvelle arme : " + str(Defs.W[c.key]["n"]))
		if not p.is_bot:
			Sfx.play("pickup")
	c.queue_free()


# ------------------------------------------------------------------ fin de partie / menus
@rpc("any_peer", "call_remote", "reliable")
func r_end() -> void:
	if end_shown:
		return
	end_shown = true
	state = "over"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var arr: Array = players.values()
	if mode == 2:
		arr.sort_custom(func(a, b): return a.gg_level > b.gg_level or (a.gg_level == b.gg_level and a.kills > b.kills))
	else:
		arr.sort_custom(func(a, b): return a.kills > b.kills or (a.kills == b.kills and a.deaths < b.deaths))
	var v := make_overlay("Fin de la partie")
	if mode == 1:
		var r := int(team_score[1])
		var bl := int(team_score[2])
		var wt := "ÉGALITÉ" if r == bl else ("L'ÉQUIPE ROUGE GAGNE" if r > bl else "L'ÉQUIPE BLEUE GAGNE")
		UI.label(v, wt, 44, Defs.team_col(1 if r >= bl else 2).lightened(0.2) if r != bl else UI.ACCENT)
		UI.label(v, "Rouge %d  —  Bleu %d" % [r, bl], 28)
	elif arr.size() > 0:
		UI.label(v, "Vainqueur : %s" % arr[0].pname, 44, UI.ACCENT)
	var i := 1
	for p in arr:
		var extra := "   (niveau %d)" % p.gg_level if mode == 2 else ""
		UI.label(v, "%d.  %s   —   %d frags / %d morts%s" % [i, p.pname, p.kills, p.deaths, extra], 26, Defs.team_col(p.team).lightened(0.3) if p.team > 0 else UI.TEXT)
		i += 1
	UI.button(v, "Retour au menu", func(): quit_requested.emit())


func make_overlay(title: String) -> VBoxContainer:
	if overlay != null:
		overlay.queue_free()
	var root := Control.new()
	root.theme = UI.make_theme()
	ui_layer.add_child(root)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	root.add_child(dim)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	root.add_child(cc)
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	cc.add_child(v)
	UI.label(v, title, 56, UI.ACCENT)
	overlay = root
	return v


func toggle_pause() -> void:
	if state == "over":
		return
	if overlay != null:
		overlay.queue_free()
		overlay = null
		if not hud.touch_mode:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var v := make_overlay("Menu")
	var arr: Array = players.values()
	arr.sort_custom(func(a, b): return a.kills > b.kills)
	for p in arr:
		UI.label(v, "%s : %d frags / %d morts" % [p.pname, p.kills, p.deaths], 24)
	UI.button(v, "Reprendre", toggle_pause)
	UI.button(v, "Quitter la partie", func(): quit_requested.emit())
