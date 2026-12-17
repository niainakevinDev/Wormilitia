class_name Crate
extends Node2D
## Caisse de ravitaillement avec parachute.

var id := 0
var kind := "weapon"
var key := "ak"
var terrain: Terrain
var landed := false
var claimed := false
var t := 0.0


func _physics_process(dt: float) -> void:
	t += dt
	if terrain != null:
		if not landed:
			if terrain.is_solid(position + Vector2(0, 13)) or position.y > terrain.water_y - 12.0:
				landed = true
			else:
				position.y += 130.0 * dt
		elif not terrain.is_solid(position + Vector2(0, 14)) and position.y < terrain.water_y - 12.0:
			landed = false
	queue_redraw()


func _draw() -> void:
	if not landed:
		var pc := Color(1, 1, 1, 0.9)
		draw_colored_polygon(PackedVector2Array([Vector2(-22, -34), Vector2(-14, -48), Vector2(0, -52), Vector2(14, -48), Vector2(22, -34)]), pc)
		draw_line(Vector2(-22, -34), Vector2(-10, -12), Color(0.9, 0.9, 0.9), 1.2)
		draw_line(Vector2(22, -34), Vector2(10, -12), Color(0.9, 0.9, 0.9), 1.2)
	var col := Color("#c98a3a")
	if kind == "health":
		col = Color("#e04b4b")
	elif kind == "ammo":
		col = Color("#4a90d9")
	elif kind == "armor":
		col = Color("#5a78a8")
	draw_rect(Rect2(-12, -12, 24, 24), col)
	draw_rect(Rect2(-12, -12, 24, 24), col.darkened(0.5), false, 2.0)
	var glow := 0.5 + 0.5 * sin(t * 5.0)
	draw_rect(Rect2(-14, -14, 28, 28), Color(1, 1, 0.6, 0.15 * glow), false, 2.0)
	match kind:
		"health":
			draw_rect(Rect2(-2.5, -8, 5, 16), Color.WHITE)
			draw_rect(Rect2(-8, -2.5, 16, 5), Color.WHITE)
		"armor":
			draw_colored_polygon(PackedVector2Array([Vector2(-7, -8), Vector2(7, -8), Vector2(7, 1), Vector2(0, 8), Vector2(-7, 1)]), Color("#dfe6f2"))
			draw_colored_polygon(PackedVector2Array([Vector2(-4.5, -6), Vector2(4.5, -6), Vector2(4.5, 0), Vector2(0, 5), Vector2(-4.5, 0)]), Color("#5a78a8"))
		"ammo":
			for i in 3:
				draw_rect(Rect2(-8 + i * 6, -7, 4, 14), Color("#ffd24a"))
		_:
			draw_circle(Vector2.ZERO, 6.0, Color("#3a2a14"))
			draw_rect(Rect2(-2, -9, 4, 18), Color("#ffd24a"))
