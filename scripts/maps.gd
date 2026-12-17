class_name MapDefs
extends RefCounted
## Cartes fixes dessinées à la main. Coordonnées en pixels de masque (1024x512, y vers le bas).
## Ordre de construction : remplissages -> découpes (tunnels, salles) -> ajouts (plateformes, structures).
## ground: polyligne [x,y,...] remplie vers le bas   fill_*/cut_*/add_*: rects [x,y,w,h], polys [x,y,...], circles [cx,cy,r]
## mirror: true = la moitié gauche est répliquée à droite.

static func get_map(i: int) -> Dictionary:
	match i:
		0:  # Collines : relief vallonné, pont, tunnel dans la colline, ruines
			return {"water": false,
				"ground": [0, 330, 90, 318, 170, 350, 240, 405, 300, 438, 380, 440, 450, 405, 520, 345, 580, 305, 650, 292, 710, 320, 770, 380, 830, 430, 900, 446, 960, 425, 1024, 410],
				"cut_circles": [[300, 440, 30], [930, 442, 26], [612, 430, 42]],
				"cut_rects": [[410, 416, 170, 26], [640, 430, 220, 24]],
				"add_rects": [[175, 372, 275, 8], [90, 250, 90, 10], [330, 300, 100, 10], [430, 230, 100, 10], [600, 190, 90, 10], [740, 260, 90, 10], [880, 330, 100, 10], [820, 340, 18, 90], [870, 360, 16, 70], [820, 332, 66, 10], [0, 250, 60, 12]]}
		1:  # Montagne de glace : tunnel traversant, puits, chambre au sommet
			return {"water": false,
				"fill_rects": [[0, 452, 1024, 60]],
				"fill_polys": [[250, 512, 330, 400, 420, 300, 470, 230, 512, 170, 554, 230, 604, 300, 694, 400, 774, 512]],
				"cut_rects": [[318, 396, 388, 28], [496, 232, 32, 168]],
				"cut_circles": [[512, 215, 36]],
				"add_rects": [[40, 350, 110, 10], [870, 350, 110, 10], [150, 260, 90, 10], [780, 260, 90, 10], [60, 170, 80, 10], [880, 170, 80, 10]],
				"add_polys": [[100, 452, 140, 400, 190, 452], [830, 452, 880, 405, 930, 452]]}
		2:  # Cavernes : réseau de salles et de galeries creusées dans la roche
			return {"water": false,
				"fill_rects": [[0, 0, 1024, 512]],
				"cut_circles": [[150, 360, 95], [512, 330, 120], [880, 370, 100], [300, 140, 75], [720, 150, 75], [512, 90, 55], [90, 160, 55], [950, 170, 55]],
				"cut_rects": [[230, 335, 180, 32], [600, 345, 200, 32], [280, 200, 34, 150], [700, 210, 34, 140], [496, 140, 32, 200], [370, 110, 100, 30], [560, 115, 100, 30], [140, 140, 100, 30], [790, 150, 110, 30], [80, 200, 36, 170], [910, 210, 36, 170], [498, 0, 28, 50]],
				"add_rects": [[90, 380, 80, 8], [450, 380, 124, 8], [840, 390, 80, 8], [250, 120, 70, 8], [700, 130, 70, 8]],
				"add_polys": [[430, 215, 445, 265, 460, 215], [560, 212, 575, 260, 590, 212], [110, 268, 125, 315, 140, 268], [850, 280, 865, 325, 880, 280]]}
		3:  # Désert : mesas, arche naturelle, pyramide à degrés avec salle intérieure
			return {"water": false,
				"fill_rects": [[0, 478, 1024, 34], [720, 430, 260, 48], [760, 385, 180, 48], [800, 340, 100, 48], [835, 295, 30, 48], [690, 300, 22, 178]],
				"fill_polys": [[60, 512, 80, 330, 120, 320, 260, 320, 300, 335, 320, 512], [380, 512, 400, 250, 440, 235, 590, 235, 630, 250, 650, 512]],
				"cut_circles": [[515, 478, 92]],
				"cut_rects": [[790, 436, 140, 34], [720, 440, 80, 28]],
				"add_rects": [[300, 332, 100, 10], [100, 250, 60, 10], [180, 200, 70, 10], [880, 250, 90, 10], [680, 292, 42, 12]],
				"add_polys": [[650, 300, 720, 300, 720, 312, 650, 330]]}
		4:  # Base militaire : complexe à étages, ascenseurs, machinerie
			return {"water": false,
				"fill_rects": [[0, 0, 1024, 26], [0, 0, 28, 512], [996, 0, 28, 512], [0, 476, 1024, 36]],
				"add_rects": [[28, 360, 300, 14], [392, 360, 240, 14], [696, 360, 300, 14], [28, 245, 220, 14], [300, 245, 424, 14], [776, 245, 220, 14], [28, 140, 300, 14], [390, 140, 244, 14], [696, 140, 300, 14], [328, 374, 16, 102], [632, 374, 16, 102], [248, 259, 16, 101], [724, 259, 16, 101], [100, 420, 80, 56], [220, 440, 50, 36], [760, 420, 80, 56], [900, 440, 50, 36], [440, 400, 144, 76], [28, 190, 100, 8], [900, 190, 96, 8]]}
		5:  # Lune : cratères et base sous dôme
			return {"water": false,
				"fill_rects": [[0, 452, 1024, 60]],
				"fill_circles": [[512, 452, 115]],
				"cut_circles": [[140, 452, 80], [330, 462, 52], [740, 452, 90], [930, 462, 55], [512, 452, 100]],
				"cut_rects": [[395, 400, 40, 52], [589, 400, 40, 52], [500, 330, 24, 40]],
				"add_rects": [[412, 490, 200, 22], [440, 410, 144, 10], [60, 320, 100, 10], [850, 320, 100, 10], [230, 250, 90, 10], [700, 250, 90, 10], [430, 180, 164, 12]]}
		6:  # Temple de la jungle : pyramide à salles, arbres géants, pont de corde
			return {"water": false,
				"ground": [0, 440, 150, 450, 300, 445, 450, 455, 574, 455, 724, 445, 874, 450, 1024, 440],
				"fill_rects": [[372, 410, 280, 55], [412, 365, 200, 45], [452, 320, 120, 45], [482, 280, 60, 40], [180, 150, 40, 310], [820, 120, 44, 340]],
				"cut_rects": [[420, 420, 184, 34], [372, 424, 60, 30], [592, 424, 60, 30], [470, 375, 84, 26], [500, 398, 24, 26]],
				"add_rects": [[492, 272, 40, 8], [90, 200, 160, 12], [130, 150, 150, 12], [40, 300, 170, 12], [220, 250, 130, 12], [740, 180, 180, 12], [860, 230, 150, 12], [760, 300, 160, 12], [900, 140, 110, 12], [220, 332, 170, 6]]}
		7:  # Forteresse : tours creuses, remparts, donjon central (symétrique)
			return {"water": false, "mirror": true,
				"fill_rects": [[0, 470, 512, 42], [40, 190, 130, 282], [170, 330, 130, 142], [400, 200, 112, 272]],
				"cut_rects": [[60, 210, 90, 242], [40, 410, 24, 60], [90, 190, 30, 24], [420, 222, 92, 232], [400, 410, 24, 60], [470, 200, 42, 26]],
				"add_rects": [[60, 300, 60, 10], [90, 380, 60, 10], [40, 176, 18, 14], [76, 176, 18, 14], [112, 176, 18, 14], [148, 176, 22, 14], [170, 318, 14, 12], [200, 318, 14, 12], [230, 318, 14, 12], [260, 318, 14, 12], [286, 318, 14, 12], [420, 330, 70, 10], [442, 400, 70, 10], [400, 186, 18, 14], [440, 186, 18, 14], [480, 186, 18, 14], [310, 420, 80, 10]]}
		_:  # Volcan : cône avec cratère et tunnel, piliers dans la lave (symétrique)
			return {"water": true, "liquid": "lava", "mirror": true,
				"fill_rects": [[0, 430, 150, 82], [200, 330, 26, 182]],
				"fill_polys": [[250, 512, 380, 330, 470, 250, 512, 236, 512, 512]],
				"cut_circles": [[512, 236, 44]],
				"cut_rects": [[300, 410, 212, 30], [496, 260, 32, 150]],
				"add_rects": [[176, 322, 74, 12], [60, 260, 100, 16], [200, 180, 100, 16], [330, 120, 110, 14], [150, 400, 50, 10], [440, 330, 72, 10]]}


static func _rect(s: PackedByteArray, mw: int, mh: int, x: int, y: int, w: int, h: int, v: int) -> void:
	for yy in range(maxi(0, y), mini(mh, y + h)):
		for xx in range(maxi(0, x), mini(mw, x + w)):
			s[yy * mw + xx] = v


static func _circle(s: PackedByteArray, mw: int, mh: int, cx: int, cy: int, r: int, v: int) -> void:
	for yy in range(maxi(0, cy - r), mini(mh, cy + r + 1)):
		for xx in range(maxi(0, cx - r), mini(mw, cx + r + 1)):
			if (xx - cx) * (xx - cx) + (yy - cy) * (yy - cy) <= r * r:
				s[yy * mw + xx] = v


static func _poly(s: PackedByteArray, mw: int, mh: int, pts: Array, v: int) -> void:
	var n := int(pts.size() / 2)
	var ymin := 100000
	var ymax := -100000
	for k in n:
		ymin = mini(ymin, int(pts[k * 2 + 1]))
		ymax = maxi(ymax, int(pts[k * 2 + 1]))
	for y in range(maxi(0, ymin), mini(mh, ymax + 1)):
		var yc := float(y) + 0.5
		var xs: Array = []
		for k in n:
			var x0 := float(pts[k * 2])
			var y0 := float(pts[k * 2 + 1])
			var x1 := float(pts[((k + 1) % n) * 2])
			var y1 := float(pts[((k + 1) % n) * 2 + 1])
			if (y0 <= yc and yc < y1) or (y1 <= yc and yc < y0):
				xs.append(x0 + (yc - y0) * (x1 - x0) / (y1 - y0))
		xs.sort()
		var j := 0
		while j + 1 < xs.size():
			for x in range(maxi(0, int(floor(xs[j]))), mini(mw, int(ceil(xs[j + 1])))):
				s[y * mw + x] = v
			j += 2


static func _flip(pts: Array, mw: int) -> Array:
	var o: Array = []
	for k in range(0, pts.size(), 2):
		o.append(mw - int(pts[k]))
		o.append(int(pts[k + 1]))
	return o


static func _apply(s: PackedByteArray, mw: int, mh: int, def: Dictionary, prefix: String, v: int) -> void:
	var mir: bool = def.get("mirror", false)
	for r in def.get(prefix + "_rects", []):
		_rect(s, mw, mh, int(r[0]), int(r[1]), int(r[2]), int(r[3]), v)
		if mir:
			_rect(s, mw, mh, mw - int(r[0]) - int(r[2]), int(r[1]), int(r[2]), int(r[3]), v)
	for c in def.get(prefix + "_circles", []):
		_circle(s, mw, mh, int(c[0]), int(c[1]), int(c[2]), v)
		if mir:
			_circle(s, mw, mh, mw - int(c[0]), int(c[1]), int(c[2]), v)
	for p in def.get(prefix + "_polys", []):
		_poly(s, mw, mh, p, v)
		if mir:
			_poly(s, mw, mh, _flip(p, mw), v)


static func rasterize(def: Dictionary, mw: int, mh: int) -> PackedByteArray:
	var s := PackedByteArray()
	s.resize(mw * mh)
	if def.has("ground"):
		var g: Array = def["ground"]
		var pts: Array = g.duplicate()
		pts.append(int(g[g.size() - 2]))
		pts.append(mh)
		pts.append(int(g[0]))
		pts.append(mh)
		_poly(s, mw, mh, pts, 1)
		if def.get("mirror", false):
			_poly(s, mw, mh, _flip(pts, mw), 1)
	_apply(s, mw, mh, def, "fill", 1)
	_apply(s, mw, mh, def, "cut", 0)
	_apply(s, mw, mh, def, "add", 1)
	return s
