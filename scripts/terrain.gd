class_name Terrain
extends Node2D
## Terrain destructible (bitmap). Un pixel de masque = TS unités monde.

signal progressed(p: float)

var solid := PackedByteArray()
var data := PackedByteArray()
var img: Image
var tex: ImageTexture
var sprite: Sprite2D
var dirty := false
var bottom_solid := true
var water_y := INF
var map_type := 0
var main_cells := PackedInt32Array()
var cw := 0
var ch := 0
const CELL := 4


var liquid := "water"
var mini_tex: ImageTexture = null
var theme := 0


func generate(_seed_v: int, map_idx: int) -> void:
	theme = map_idx
	map_type = map_idx
	var def := MapDefs.get_map(map_idx)
	var water: bool = def["water"]
	bottom_solid = not water
	liquid = str(def.get("liquid", "water"))
	if water:
		water_y = Defs.WORLD_H * 0.9
	var mw := Defs.MAP_W
	var mh := Defs.MAP_H
	solid = MapDefs.rasterize(def, mw, mh)
	if bottom_solid:
		for y in range(mh - 6, mh):
			for x in mw:
				solid[y * mw + x] = 1
	data.resize(mw * mh * 2)
	for y in mh:
		var base := y * mw
		for x in mw:
			if solid[base + x] == 1:
				data[(base + x) * 2] = 255
		if y % 32 == 0:
			progressed.emit(float(y) / mh)
			await get_tree().process_frame
	await _compute_spawn_cells()
	var mimg := Image.create(256, 128, false, Image.FORMAT_RGBA8)
	for my in 128:
		for mx in 256:
			if solid[(my * 4 + 2) * mw + mx * 4 + 2] == 1:
				mimg.set_pixel(mx, my, Color(0.85, 0.9, 0.95, 0.75))
	mini_tex = ImageTexture.create_from_image(mimg)
	img = Image.create_from_data(mw, mh, false, Image.FORMAT_RG8, data)
	tex = ImageTexture.create_from_image(img)
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2(Defs.TS, Defs.TS)
	sprite.texture = tex
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/terrain.gdshader")
	var nz := FastNoiseLite.new()
	nz.seed = 7 + map_idx
	nz.frequency = 0.02
	nz.fractal_octaves = 3
	mat.set_shader_parameter("noise_tex", ImageTexture.create_from_image(nz.get_seamless_image(256, 256)))
	mat.set_shader_parameter("map_px", Vector2(mw, mh))
	_palette(mat, theme)
	sprite.material = mat
	add_child(sprite)
	progressed.emit(1.0)


func _pal_dict(ga: Vector3, gb: Vector3, da: Vector3, db: Vector3, rk: Vector3, ol: Vector3, metal: float = 0.0, brick: float = 0.0) -> Dictionary:
	return {"grass_a": ga, "grass_b": gb, "dirt_a": da, "dirt_b": db, "rock": rk, "outline_col": ol, "metal": metal, "brick": brick}


func _palette(mat: ShaderMaterial, t: int) -> void:
	var p := {}
	match t:
		0:
			p = _pal_dict(Vector3(0.36, 0.50, 0.24), Vector3(0.22, 0.34, 0.16), Vector3(0.42, 0.34, 0.25), Vector3(0.25, 0.20, 0.15), Vector3(0.46, 0.47, 0.49), Vector3(0.05, 0.045, 0.04))
		1:
			p = _pal_dict(Vector3(0.88, 0.92, 0.96), Vector3(0.70, 0.78, 0.86), Vector3(0.46, 0.52, 0.60), Vector3(0.27, 0.32, 0.41), Vector3(0.60, 0.66, 0.74), Vector3(0.04, 0.06, 0.10))
		2:
			p = _pal_dict(Vector3(0.24, 0.52, 0.48), Vector3(0.14, 0.34, 0.34), Vector3(0.30, 0.26, 0.34), Vector3(0.15, 0.13, 0.19), Vector3(0.46, 0.42, 0.52), Vector3(0.03, 0.02, 0.06))
		3:
			p = _pal_dict(Vector3(0.74, 0.62, 0.38), Vector3(0.60, 0.48, 0.28), Vector3(0.66, 0.50, 0.32), Vector3(0.46, 0.32, 0.20), Vector3(0.58, 0.42, 0.34), Vector3(0.14, 0.08, 0.04))
		4:
			p = _pal_dict(Vector3(0.80, 0.64, 0.10), Vector3(0.08, 0.08, 0.10), Vector3(0.40, 0.44, 0.48), Vector3(0.21, 0.24, 0.28), Vector3(0.5, 0.54, 0.6), Vector3(0.03, 0.035, 0.05), 1.0)
		5:
			p = _pal_dict(Vector3(0.62, 0.62, 0.66), Vector3(0.46, 0.46, 0.50), Vector3(0.42, 0.42, 0.46), Vector3(0.25, 0.25, 0.29), Vector3(0.56, 0.56, 0.62), Vector3(0.03, 0.03, 0.06))
		6:
			p = _pal_dict(Vector3(0.22, 0.42, 0.20), Vector3(0.12, 0.28, 0.14), Vector3(0.30, 0.24, 0.14), Vector3(0.16, 0.12, 0.07), Vector3(0.36, 0.40, 0.32), Vector3(0.02, 0.05, 0.02))
		7:
			p = _pal_dict(Vector3(0.52, 0.52, 0.57), Vector3(0.36, 0.36, 0.41), Vector3(0.44, 0.42, 0.46), Vector3(0.25, 0.23, 0.28), Vector3(0.5, 0.48, 0.54), Vector3(0.04, 0.03, 0.05), 0.0, 1.0)
		_:
			p = _pal_dict(Vector3(0.95, 0.40, 0.08), Vector3(0.30, 0.10, 0.05), Vector3(0.17, 0.13, 0.14), Vector3(0.08, 0.06, 0.07), Vector3(0.90, 0.34, 0.07), Vector3(0.015, 0.01, 0.01))
	for k in p:
		mat.set_shader_parameter(k, p[k])


func _process(_dt: float) -> void:
	if dirty and tex != null:
		tex.update(img)
		dirty = false


func is_solid(p: Vector2) -> bool:
	var x := floori(p.x / Defs.TS)
	var y := floori(p.y / Defs.TS)
	if x < 0 or x >= Defs.MAP_W:
		return true
	if y < 0:
		return false
	if y >= Defs.MAP_H:
		return bottom_solid
	return solid[y * Defs.MAP_W + x] == 1


func carve(_wp: Vector2, _r_world: float) -> void:
	return  # terrain indestructible


func _carve_unused(wp: Vector2, r_world: float) -> void:
	var mw := Defs.MAP_W
	var mh := Defs.MAP_H
	var cx := int(wp.x / Defs.TS)
	var cy := int(wp.y / Defs.TS)
	var r := int(ceil(r_world / Defs.TS))
	var r2 := r * r
	var rim2 := (r + 2) * (r + 2)
	for y in range(maxi(0, cy - r - 2), mini(mh, cy + r + 3)):
		if bottom_solid and y >= mh - 3:
			continue
		for x in range(maxi(0, cx - r - 2), mini(mw, cx + r + 3)):
			var i := y * mw + x
			if solid[i] == 0:
				continue
			var dx := x - cx
			var dy := y - cy
			var d2 := dx * dx + dy * dy
			if d2 <= r2:
				solid[i] = 0
				img.set_pixel(x, y, Color(0, 0, 0))
			elif d2 <= rim2:
				img.set_pixel(x, y, Color(1, 1, 0))
	dirty = true


func raycast(from: Vector2, dir: Vector2, maxd: float) -> Vector2:
	var d := 0.0
	while d < maxd:
		var p := from + dir * d
		if is_solid(p):
			return p
		d += 3.0
	return Vector2.INF


func normal_at(p: Vector2) -> Vector2:
	var n := Vector2.ZERO
	for i in 16:
		var a := TAU * float(i) / 16.0
		var d := Vector2(cos(a), sin(a))
		if is_solid(p + d * 5.0):
			n -= d
	if n.length() < 0.01:
		return Vector2.UP
	return n.normalized()


func _free_above(x: int, y: int) -> bool:
	var mw := Defs.MAP_W
	for yy in range(y - 14, y):
		if yy < 0:
			continue
		for xx in range(x - 4, x + 5):
			if solid[yy * mw + xx] == 1:
				return false
	return true


func _compute_spawn_cells() -> void:
	# Repère la plus grande zone d'air "praticable" (assez large pour un joueur) : on n'y fait apparaître
	# les joueurs que là, donc jamais dans une poche fermée ni dans la roche.
	var mw := Defs.MAP_W
	var mh := Defs.MAP_H
	cw = mw / CELL
	ch = mh / CELL
	var n := cw * ch
	var freec := PackedByteArray()
	freec.resize(n)
	for cy in ch:
		for cx in cw:
			var ok := 1
			var x0 := cx * CELL
			var y0 := cy * CELL
			for yy in range(y0, y0 + CELL):
				var b := yy * mw + x0
				for xx in CELL:
					if solid[b + xx] == 1:
						ok = 0
						break
				if ok == 0:
					break
			freec[cy * cw + cx] = ok
		if cy % 16 == 0:
			await get_tree().process_frame
	var roomy := PackedByteArray()
	roomy.resize(n)
	for cy in range(0, ch - 2):
		for cx in range(0, cw - 1):
			var c := cy * cw + cx
			if freec[c] == 1 and freec[c + 1] == 1 and freec[c + cw] == 1 and freec[c + cw + 1] == 1 and freec[c + 2 * cw] == 1 and freec[c + 2 * cw + 1] == 1:
				roomy[c] = 1
	var label := PackedInt32Array()
	label.resize(n)
	var queue := PackedInt32Array()
	queue.resize(n)
	var cur_id := 0
	var best_id := 0
	var best_size := 0
	for start in n:
		if roomy[start] == 0 or label[start] != 0:
			continue
		cur_id += 1
		var head := 0
		var tail := 0
		queue[tail] = start
		tail += 1
		label[start] = cur_id
		while head < tail:
			var c2 := queue[head]
			head += 1
			var cx2 := c2 % cw
			var cy2 := c2 / cw
			if cx2 > 0 and roomy[c2 - 1] == 1 and label[c2 - 1] == 0:
				label[c2 - 1] = cur_id
				queue[tail] = c2 - 1
				tail += 1
			if cx2 < cw - 1 and roomy[c2 + 1] == 1 and label[c2 + 1] == 0:
				label[c2 + 1] = cur_id
				queue[tail] = c2 + 1
				tail += 1
			if cy2 > 0 and roomy[c2 - cw] == 1 and label[c2 - cw] == 0:
				label[c2 - cw] = cur_id
				queue[tail] = c2 - cw
				tail += 1
			if cy2 < ch - 1 and roomy[c2 + cw] == 1 and label[c2 + cw] == 0:
				label[c2 + cw] = cur_id
				queue[tail] = c2 + cw
				tail += 1
		if tail > best_size:
			best_size = tail
			best_id = cur_id
	main_cells = PackedInt32Array()
	for i in n:
		if label[i] == best_id and best_id != 0:
			main_cells.append(i)


func find_spawn(avoid: Array) -> Vector2:
	var mw := Defs.MAP_W
	var mh := Defs.MAP_H
	var best := Vector2.INF
	var best_score := -1.0
	for attempt in 40:
		var x := 0
		var y := 0
		if main_cells.size() > 0:
			var c := main_cells[randi() % main_cells.size()]
			x = (c % cw) * CELL + CELL
			y = (c / cw) * CELL
		else:
			x = randi_range(20, mw - 20)
			y = randi_range(2, mh - 30)
		if x < 6 or x > mw - 7:
			continue
		var found := -1
		for yy in range(y, mh - 2):
			if solid[yy * mw + x] == 1:
				found = yy
				break
		if found < 0 or found - y > 140 or not _free_above(x, found):
			continue
		var p := Vector2(x * Defs.TS + 1.5, found * Defs.TS - 1.0)
		var score := 9999.0
		for a in avoid:
			score = minf(score, p.distance_to(a))
		if score > best_score:
			best_score = score
			best = p
	if not is_finite(best.x):
		# dernier recours : premier sol libre trouvé depuis le haut, au centre de la carte
		for xx in range(mw / 2, mw - 8, 12):
			for yy in range(2, mh - 2):
				if solid[yy * mw + xx] == 1:
					if _free_above(xx, yy):
						return Vector2(xx * Defs.TS + 1.5, yy * Defs.TS - 1.0)
					break
		return Vector2(Defs.WORLD_W * 0.5, 60.0)
	return best
