class_name MenuBG
extends Control
## Fond de menu sobre : ciel crépusculaire, crêtes sombres, faisceau de projecteur.

var t := 0.0


func _process(dt: float) -> void:
	if visible:
		t += dt
		queue_redraw()


func _draw() -> void:
	var s := size
	var top := Color("#070b10")
	var bot := Color("#2b3a3e")
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y)]), PackedColorArray([top, top, bot, bot]))
	for i in 60:
		var h := fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)
		var h2 := fposmod(sin(float(i) * 78.233) * 12345.678, 1.0)
		draw_circle(Vector2(h * s.x, h2 * s.y * 0.5), 1.0, Color(1, 1, 1, 0.25 + 0.2 * sin(t + i)))
	# faisceau de projecteur
	var ang := -1.2 + sin(t * 0.35) * 0.35
	var o := Vector2(s.x * 0.18, s.y * 0.9)
	var d1 := Vector2.from_angle(ang - 0.05) * s.y * 1.4
	var d2 := Vector2.from_angle(ang + 0.05) * s.y * 1.4
	draw_colored_polygon(PackedVector2Array([o, o + d1, o + d2]), Color(0.8, 0.9, 1.0, 0.06))
	for li in 3:
		var pts := PackedVector2Array()
		var x := 0.0
		while x <= s.x + 40.0:
			pts.append(Vector2(x, s.y * (0.66 + 0.09 * li) + sin(x * 0.004 * (li + 1) + li * 2.0) * (46.0 - li * 10.0) + sin(x * 0.013 + li) * 8.0))
			x += 40.0
		pts.append(Vector2(s.x + 40.0, s.y))
		pts.append(Vector2(0, s.y))
		var c: Color = [Color("#1d2a30"), Color("#141e22"), Color("#0b1215")][li]
		draw_colored_polygon(pts, c)
	draw_rect(Rect2(0, 0, s.x, 6), Color(UI.ACCENT.r, UI.ACCENT.g, UI.ACCENT.b, 0.9))
