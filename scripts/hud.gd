class_name Hud
extends Control
## Interface en jeu : sticks tactiles (style Mini Militia), boutons, barres, kill-feed.

var game
var font: Font
var touch_mode := false
var touches := {}
var move := Vector2.ZERO
var aim_v := Vector2.ZERO
var pressed := {}
var slot_rects: Array = []

const R := 90.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = ThemeDB.fallback_font
	touch_mode = OS.has_feature("mobile")


func _process(_dt: float) -> void:
	size = get_viewport_rect().size
	queue_redraw()


func buttons() -> Array:
	var w := size.x
	var h := size.y
	return [
		{"id": "gren", "c": Vector2(w - 70, h - 300), "t": "Bombe"},
		{"id": "gtype", "c": Vector2(w - 165, h - 300), "t": "Type"},
		{"id": "swap", "c": Vector2(w - 70, h - 400), "t": "Arme"},
		{"id": "reload", "c": Vector2(w - 70, h - 500), "t": "Rech."},
		{"id": "rope", "c": Vector2(70, h - 300), "t": "Corde"},
		{"id": "menu", "c": Vector2(w - 50, 44), "t": "Menu"},
	]


func _input(event: InputEvent) -> void:
	if not touch_mode or game == null or game.overlay != null:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_down(event.index, event.position)
		else:
			_up(event.index)
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position)


func _down(idx: int, pos: Vector2) -> void:
	var l: Player = game.local
	for i in slot_rects.size():
		if slot_rects[i].has_point(pos) and l != null:
			l.select_slot(i)
			touches[idx] = {"role": "ui"}
			return
	for b in buttons():
		var r := 34.0 if b["id"] == "menu" else 44.0
		if pos.distance_to(b["c"]) < r + 12.0:
			pressed[b["id"]] = true
			touches[idx] = {"role": "ui"}
			return
	var left := pos.x < size.x * 0.5
	var role := "left" if left else "right"
	for k in touches:
		if touches[k]["role"] == role:
			return
	touches[idx] = {"role": role, "origin": pos, "pos": pos}


func _drag(idx: int, pos: Vector2) -> void:
	if not touches.has(idx):
		return
	var tc: Dictionary = touches[idx]
	if tc["role"] == "ui":
		return
	tc["pos"] = pos
	var v: Vector2 = pos - tc["origin"]
	if v.length() > R:
		tc["origin"] = pos - v.normalized() * R
		v = v.normalized() * R
	if tc["role"] == "left":
		move = v / R
	else:
		aim_v = v / R


func _up(idx: int) -> void:
	if not touches.has(idx):
		return
	var role: String = touches[idx]["role"]
	touches.erase(idx)
	if role == "left":
		move = Vector2.ZERO
	elif role == "right":
		aim_v = Vector2.ZERO


func txt(p: Vector2, s: String, fs: int, col: Color = UI.TEXT, al: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, wd: float = -1.0) -> void:
	draw_string(font, p + Vector2(1.2, 1.2), s, al, wd, fs, Color(0, 0, 0, 0.75))
	draw_string(font, p, s, al, wd, fs, col)


func panel(r: Rect2, accent: bool = true) -> void:
	draw_rect(r, Color(0.04, 0.05, 0.04, 0.62))
	draw_rect(r, Color(1, 1, 1, 0.07), false, 1.0)
	if accent:
		draw_rect(Rect2(r.position, Vector2(3, r.size.y)), UI.ACCENT)


func vignette(w: float, h: float, col: Color, a: float, thick: float) -> void:
	var c0 := Color(col.r, col.g, col.b, a)
	var c1 := Color(col.r, col.g, col.b, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(thick, 0), Vector2(thick, h), Vector2(0, h)]), PackedColorArray([c0, c1, c1, c0]))
	draw_polygon(PackedVector2Array([Vector2(w - thick, 0), Vector2(w, 0), Vector2(w, h), Vector2(w - thick, h)]), PackedColorArray([c1, c0, c0, c1]))
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, thick), Vector2(0, thick)]), PackedColorArray([c0, c0, c1, c1]))
	draw_polygon(PackedVector2Array([Vector2(0, h - thick), Vector2(w, h - thick), Vector2(w, h), Vector2(0, h)]), PackedColorArray([c1, c1, c0, c0]))


func _draw() -> void:
	if game == null or game.state == "load":
		return
	var w := size.x
	var h := size.y
	var l: Player = game.local
	vignette(w, h, Color.BLACK, 0.35, 150.0)
	if l != null and l.alive and l.hp < 30.0 and game.state == "play":
		vignette(w, h, Color(0.8, 0.0, 0.0), 0.25 + 0.2 * sin(Time.get_ticks_msec() * 0.008), 200.0)
	if game.hit_t > 0.0:
		vignette(w, h, Color(0.9, 0.05, 0.05), game.hit_t * 1.1, 220.0)
		if game.hit_dir:
			var cc0 := Vector2(w * 0.5, h * 0.5)
			draw_arc(cc0, minf(w, h) * 0.32, game.hit_ang - 0.35, game.hit_ang + 0.35, 12, Color(1, 0.15, 0.1, game.hit_t * 2.0), 10.0)
	if l != null:
		panel(Rect2(16, 14, 300, 84))
		var f := clampf(l.hp / 100.0, 0.0, 1.0)
		txt(Vector2(28, 33), "SANTÉ", 13, UI.MUTED)
		txt(Vector2(284, 33), "%d" % int(l.hp), 15, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, 20.0)
		draw_rect(Rect2(28, 39, 276, 10), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(28, 39, 276.0 * f, 10), Color("#7aa050").lerp(Color("#d04a38"), 1.0 - minf(1.0, f * 1.6)))
		draw_rect(Rect2(28, 54, 276, 6), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(28, 54, 276.0 * clampf(l.armor / 100.0, 0.0, 1.0), 6), Color("#6a8cc8"))
		txt(Vector2(28, 74), "PROPULSEURS", 13, UI.MUTED)
		draw_rect(Rect2(90, 66, 214, 5), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(90, 66, 214.0 * clampf(l.fuel / 100.0, 0.0, 1.0), 5), Color("#5aa0c8"))
		txt(Vector2(28, 90), "BLINDAGE %d" % int(l.armor), 11, Color("#6a8cc8"))
		txt(Vector2(20, 118), "FRAGS %d" % l.kills, 16, UI.ACCENT)
		var gk: String = Defs.GRENADES[l.gsel % Defs.GRENADES.size()]
		txt(Vector2(20, 138), "%s  x%d" % [str(Defs.W[gk]["n"]).to_upper(), int(l.gcount.get(gk, 0))], 14, UI.MUTED)
	# minimap
	var mr := Rect2(330, 14, 176, 92)
	panel(mr, false)
	if game.terrain != null and game.terrain.mini_tex != null:
		draw_texture_rect(game.terrain.mini_tex, Rect2(mr.position + Vector2(4, 4), Vector2(168, 84)), false)
	for c in game.crates.values():
		var cp := mr.position + Vector2(4, 4) + Vector2(c.position.x / Defs.WORLD_W * 168.0, c.position.y / Defs.WORLD_H * 84.0)
		draw_rect(Rect2(cp - Vector2(1.5, 1.5), Vector2(3, 3)), Color("#ffd34a"))
	for p in game.players.values():
		if not p.alive:
			continue
		var pp := mr.position + Vector2(4, 4) + Vector2(p.position.x / Defs.WORLD_W * 168.0, (p.position.y - 17.0) / Defs.WORLD_H * 84.0)
		var dc := Color("#e0453a")
		if p.team > 0:
			dc = Defs.team_col(p.team)
		if l != null and p == l:
			draw_circle(pp, 4.0 + sin(Time.get_ticks_msec() * 0.01), Color.WHITE)
		else:
			draw_circle(pp, 2.6, dc)
	# haut centre
	var tw := 260.0 if game.mode == 1 else 150.0
	panel(Rect2(w * 0.5 - tw * 0.5, 0, tw, 46), false)
	draw_rect(Rect2(w * 0.5 - tw * 0.5, 44, tw, 2), UI.ACCENT)
	if game.time_limit > 0.0:
		var tl := maxf(0.0, game.match_t)
		txt(Vector2(w * 0.5 - tw * 0.5, 28), "%d:%02d" % [floori(tl / 60.0), int(tl) % 60], 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, tw)
	else:
		txt(Vector2(w * 0.5 - tw * 0.5, 28), "--:--", 26, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER, tw)
	if game.mode == 1:
		txt(Vector2(w * 0.5 - tw * 0.5 + 10, 30), "%d" % int(game.team_score[1]), 26, Defs.team_col(1).lightened(0.2))
		txt(Vector2(w * 0.5 + tw * 0.5 - 70, 30), "%d" % int(game.team_score[2]), 26, Defs.team_col(2).lightened(0.2), HORIZONTAL_ALIGNMENT_RIGHT, 60.0)
		txt(Vector2(w * 0.5 - tw * 0.5, 62), "ÉQUIPES · OBJECTIF %d" % (game.frag_limit * 2), 12, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER, tw)
	elif game.mode == 2:
		var lv := 0
		if l != null:
			lv = l.gg_level
		txt(Vector2(w * 0.5 - tw * 0.5, 62), "COURSE AUX ARMES · NIVEAU %d/%d" % [mini(lv + 1, Defs.GG.size()), Defs.GG.size()], 12, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER, tw + 120.0)
	else:
		txt(Vector2(w * 0.5 - tw * 0.5, 62), "OBJECTIF %d FRAGS" % game.frag_limit, 12, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER, tw)
	# journal des éliminations
	var y := 84.0
	var rx := w - 16.0 - 380.0
	if touch_mode:
		rx -= 70.0
	for e in game.feed:
		var al := clampf(3.0 - float(e["age"]) * 0.5, 0.0, 1.0)
		draw_rect(Rect2(rx, y - 16.0, 380, 22), Color(0, 0, 0, 0.45 * al))
		txt(Vector2(rx, y), str(e["t"]), 15, Color(UI.TEXT.r, UI.TEXT.g, UI.TEXT.b, al), HORIZONTAL_ALIGNMENT_RIGHT, 372.0)
		y += 25.0
	# annonces
	if game.ann_t > 0.0:
		var pop := 1.0 + clampf(game.ann_t - 1.8, 0.0, 0.4) * 1.2
		var fa := clampf(game.ann_t * 2.0, 0.0, 1.0)
		var ac: Color = game.ann_col
		ac.a = fa
		txt(Vector2(0, h * 0.27), game.ann_text, int(40.0 * pop), ac, HORIZONTAL_ALIGNMENT_CENTER, w)
	# arme courante + emplacements
	slot_rects.clear()
	if l != null and l.alive and l.slots.size() > 0:
		var s: Dictionary = l.slots[l.cur]
		var wd: Dictionary = Defs.W[s["k"]]
		var pr := Rect2(w * 0.5 - 170, h - 74, 340, 62)
		panel(pr)
		txt(pr.position + Vector2(14, 22), str(wd["n"]).to_upper(), 16, UI.MUTED)
		var res := "∞" if int(s["res"]) < 0 else str(int(s["res"]))
		txt(pr.position + Vector2(14, 54), "%d" % int(s["mag"]), 34, Color.WHITE)
		txt(pr.position + Vector2(76, 54), "/ %s" % res, 20, UI.MUTED)
		if l.reload_t > 0.0:
			var tot := float(wd["rl"])
			draw_rect(Rect2(pr.position.x, pr.position.y + pr.size.y - 4, pr.size.x * (1.0 - l.reload_t / tot), 4), UI.ACCENT)
			txt(pr.position + Vector2(200, 54), "RECHARGE", 14, UI.ACCENT)
		var n := l.slots.size()
		var sw := 104.0
		var sx0 := w * 0.5 - (float(n) * sw) * 0.5
		for i in n:
			var r := Rect2(sx0 + float(i) * sw, h - 108, sw - 4, 30)
			slot_rects.append(r)
			var sel := i == l.cur
			draw_rect(r, Color(0.04, 0.05, 0.04, 0.62 if not sel else 0.85))
			draw_rect(Rect2(r.position.x, r.position.y + r.size.y - 3, r.size.x, 3), UI.ACCENT if sel else UI.OLIVE)
			var nm := str(Defs.W[l.slots[i]["k"]]["n"]).to_upper()
			if nm.length() > 11:
				nm = nm.substr(0, 10) + "."
			txt(r.position + Vector2(6, 20), "%d %s" % [i + 1, nm], 13, Color.WHITE if sel else UI.MUTED)
	if l != null and not l.alive and game.state == "play":
		draw_rect(Rect2(0, h * 0.36, w, 96), Color(0, 0, 0, 0.5))
		txt(Vector2(0, h * 0.36 + 44), "ÉLIMINÉ", 44, Color("#e06a50"), HORIZONTAL_ALIGNMENT_CENTER, w)
		var kn := ""
		var kp: Player = game.players.get(l.last_attacker)
		if kp != null:
			kn = " par %s" % kp.pname
		txt(Vector2(0, h * 0.36 + 78), "Déploiement dans %d%s" % [ceili(l.respawn_t), kn], 20, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER, w)
	if game.notice_t > 0.0:
		panel(Rect2(w * 0.5 - 200, 96, 400, 30))
		txt(Vector2(w * 0.5 - 200, 117), game.notice.to_upper(), 16, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER, 400.0)
	if game.show_board:
		draw_board(w, h)
	# compte à rebours
	if game.countdown > 0.0:
		draw_rect(Rect2(0, h * 0.3, w, 150), Color(0, 0, 0, 0.45))
		txt(Vector2(0, h * 0.3 + 38), str(Defs.MAPS[int(game.settings["map"])]).to_upper(), 24, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER, w)
		txt(Vector2(0, h * 0.3 + 120), str(ceili(game.countdown)), 84, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER, w)
	# marqueur de touche
	if game.hit_mark_t > 0.0:
		var hc := Vector2(w * 0.5, h * 0.5) if touch_mode else get_local_mouse_position()
		var ha := clampf(game.hit_mark_t * 6.0, 0.0, 1.0)
		for sg in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			draw_line(hc + sg * 8.0, hc + sg * 16.0, Color(1, 1, 1, ha), 3.0)
	if game.flash_a > 0.0:
		draw_rect(Rect2(0, 0, w, h), Color(1, 0.95, 0.8, game.flash_a))
	if touch_mode:
		draw_touch(w, h)
	else:
		var mp := get_local_mouse_position()
		var cc := Color(1, 1, 1, 0.9)
		draw_line(mp + Vector2(-14, 0), mp + Vector2(-5, 0), cc, 2.0)
		draw_line(mp + Vector2(14, 0), mp + Vector2(5, 0), cc, 2.0)
		draw_line(mp + Vector2(0, -14), mp + Vector2(0, -5), cc, 2.0)
		draw_line(mp + Vector2(0, 14), mp + Vector2(0, 5), cc, 2.0)
		draw_circle(mp, 1.5, UI.ACCENT)


func draw_board(w: float, h: float) -> void:
	var x0 := w * 0.5 - 280.0
	panel(Rect2(x0, h * 0.18, 560, 62.0 + game.players.size() * 34.0))
	txt(Vector2(x0 + 16, h * 0.18 + 34), "JOUEUR", 15, UI.ACCENT)
	txt(Vector2(x0 + 340, h * 0.18 + 34), "FRAGS", 15, UI.ACCENT)
	txt(Vector2(x0 + 430, h * 0.18 + 34), "MORTS", 15, UI.ACCENT)
	if game.mode == 2:
		txt(Vector2(x0 + 500, h * 0.18 + 34), "NIV.", 15, UI.ACCENT)
	var arr: Array = game.players.values()
	arr.sort_custom(func(a, b): return a.kills > b.kills)
	var y := h * 0.18 + 68.0
	for p in arr:
		var nc: Color = Color.WHITE if (p.mine and not p.is_bot) else UI.TEXT
		if p.team > 0:
			nc = Defs.team_col(p.team).lightened(0.3)
		txt(Vector2(x0 + 16, y), str(p.pname), 20, nc)
		txt(Vector2(x0 + 340, y), str(p.kills), 20)
		txt(Vector2(x0 + 430, y), str(p.deaths), 20, UI.MUTED)
		if game.mode == 2:
			txt(Vector2(x0 + 500, y), str(p.gg_level + 1), 20, UI.ACCENT)
		y += 34.0


func glyph(id: String, c: Vector2) -> void:
	var col := Color(1, 1, 1, 0.8)
	match id:
		"gren":
			draw_circle(c + Vector2(0, 4), 11.0, Color(0, 0, 0, 0))
			draw_arc(c + Vector2(0, 4), 11.0, 0.0, TAU, 20, col, 2.5)
			draw_rect(Rect2(c.x - 4, c.y - 13, 8, 5), col)
			draw_line(c + Vector2(4, -11), c + Vector2(12, -8), col, 2.0)
		"swap", "gtype":
			draw_line(c + Vector2(-13, -6), c + Vector2(13, -6), col, 2.5)
			draw_colored_polygon(PackedVector2Array([c + Vector2(13, -12), c + Vector2(20, -6), c + Vector2(13, 0)]), col)
			draw_line(c + Vector2(13, 7), c + Vector2(-13, 7), col, 2.5)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-13, 1), c + Vector2(-20, 7), c + Vector2(-13, 13)]), col)
		"reload":
			draw_arc(c, 13.0, 0.6, 5.4, 20, col, 2.5)
			draw_colored_polygon(PackedVector2Array([c + Vector2(13, -8), c + Vector2(6, -10), c + Vector2(12, 0)]), col)
		"rope":
			draw_line(c + Vector2(0, 14), c + Vector2(0, -6), col, 2.5)
			draw_arc(c + Vector2(6, -6), 6.0, PI, TAU + 0.6, 12, col, 2.5)
		"menu":
			for k in 3:
				draw_line(c + Vector2(-9, -7 + k * 7), c + Vector2(9, -7 + k * 7), col, 2.5)


func draw_touch(w: float, h: float) -> void:
	var lo := Vector2(170, h - 140)
	var ro := Vector2(w - 190, h - 130)
	var lk := lo
	var rk := ro
	var la := 0.3
	var ra := 0.3
	for k in touches:
		var tc: Dictionary = touches[k]
		if tc["role"] == "left":
			lo = tc["origin"]
			lk = tc["pos"]
			la = 0.6
		elif tc["role"] == "right":
			ro = tc["origin"]
			rk = tc["pos"]
			ra = 0.6
	var firing := aim_v.length() > 0.6
	draw_circle(lo, R, Color(0, 0, 0, 0.22))
	draw_arc(lo, R, 0, TAU, 48, Color(1, 1, 1, la), 2.0)
	draw_arc(lo, R * 0.4, 0, TAU, 32, Color(1, 1, 1, la * 0.4), 1.5)
	draw_circle(lk, 28.0, Color(1, 1, 1, la * 0.6))
	draw_circle(ro, R, Color(0, 0, 0, 0.22))
	var rc := Color(UI.ACCENT.r, UI.ACCENT.g, UI.ACCENT.b, 0.95 if firing else ra)
	draw_arc(ro, R, 0, TAU, 48, rc, 2.0)
	for k in 4:
		var a := float(k) * PI * 0.5
		draw_line(ro + Vector2.from_angle(a) * (R * 0.55), ro + Vector2.from_angle(a) * (R * 0.85), Color(rc.r, rc.g, rc.b, rc.a * 0.7), 2.0)
	draw_circle(rk, 28.0, Color(rc.r, rc.g, rc.b, 0.65 if firing else ra * 0.6))
	for b in buttons():
		var r := 34.0 if b["id"] == "menu" else 42.0
		draw_circle(b["c"], r, Color(0.04, 0.05, 0.04, 0.55))
		draw_arc(b["c"], r, 0, TAU, 32, Color(1, 1, 1, 0.45), 2.0)
		glyph(str(b["id"]), b["c"] + Vector2(0, -4 if b["id"] != "menu" else 0))
		if b["id"] != "menu":
			txt(b["c"] + Vector2(-r, 30), str(b["t"]).to_upper(), 11, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0)
